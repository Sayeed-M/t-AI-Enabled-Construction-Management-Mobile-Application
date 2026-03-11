import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../tasks/domain/task_model.dart';
import '../../worker/domain/points_model.dart';
import '../../auth/domain/user_model.dart';
import '../../worker/domain/attendance_model.dart';

class WorkerDailySummaryScreen extends StatefulWidget {
  const WorkerDailySummaryScreen({super.key});

  @override
  State<WorkerDailySummaryScreen> createState() =>
      _WorkerDailySummaryScreenState();
}

class _WorkerDailySummaryScreenState extends State<WorkerDailySummaryScreen> {
  void _clockOut(AttendanceModel todayRecord) async {
    final box = Hive.box<AttendanceModel>('attendanceBox');

    // Check Out
    final updatedRecord = AttendanceModel(
        id: todayRecord.id,
        workerId: todayRecord.workerId,
        projectId: todayRecord.projectId,
        checkInTime: todayRecord.checkInTime,
        checkOutTime: DateTime.now(),
        location: todayRecord.location,
        date: todayRecord.date);

    final key = box.keys.firstWhere((k) => box.get(k)?.id == todayRecord.id);
    await box.put(key, updatedRecord);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Clocked Out Successfully!')));
      Navigator.pop(context); // Go back to dashboard
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Summary')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ValueListenableBuilder(
            valueListenable: Hive.box<TaskModel>('tasksBox').listenable(),
            builder: (context, Box<TaskModel> taskBox, _) {
              final userBox = Hive.box<UserModel>('usersBox');
              final worker = userBox.values
                  .firstWhere((u) => u.role.toLowerCase() == 'worker');

              // Calculate Stats
              final today = DateTime.now();
              final completedToday = taskBox.values
                  .where((t) =>
                      (t.assignedWorkerIds.contains(worker.id.toString()) ||
                          t.assigneeId == worker.id) &&
                      t.status == 'done' &&
                      t.updatedAt.day == today.day &&
                      t.updatedAt.month == today.month &&
                      t.updatedAt.year == today.year)
                  .toList();

              // Points Today
              final pointsBox = Hive.box<PointsModel>('pointsBox');
              final pointsToday = pointsBox.values
                  .where((p) =>
                      p.workerId == worker.id.toString() &&
                      p.timestamp.day == today.day &&
                      p.timestamp.month == today.month &&
                      p.timestamp.year == today.year)
                  .fold(0, (sum, item) => sum + item.points);

              // Attendance Record
              final attendanceBox = Hive.box<AttendanceModel>('attendanceBox');
              final attendanceRecord = attendanceBox.values
                  .cast<AttendanceModel?>()
                  .firstWhere(
                      (a) =>
                          a != null &&
                          a.workerId == worker.id &&
                          a.date.year == today.year &&
                          a.date.month == today.month &&
                          a.date.day == today.day,
                      orElse: () => null);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text("Today's Performance",
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  _buildSummaryCard(
                    title: 'Tasks Completed',
                    value: completedToday.length.toString(),
                    icon: Icons.check_circle,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryCard(
                    title: 'Points Earned',
                    value: '+$pointsToday',
                    icon: Icons.star,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryCard(
                    title: 'Attendance',
                    value: attendanceRecord != null ? 'Present' : 'Not Marked',
                    icon: Icons.access_time,
                    color: attendanceRecord != null ? Colors.green : Colors.red,
                  ),
                  const SizedBox(height: 48),
                  if (attendanceRecord != null &&
                      attendanceRecord.checkOutTime == null)
                    SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () => _clockOut(attendanceRecord),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white),
                        icon: const Icon(Icons.exit_to_app),
                        label: const Text('CLOCK OUT & FINISH DAY',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    )
                  else if (attendanceRecord != null &&
                      attendanceRecord.checkOutTime != null)
                    const Center(
                        child: Text('You have already clocked out.',
                            style: TextStyle(color: Colors.grey, fontSize: 16)))
                  else
                    const Center(
                        child: Text('Please check-in first.',
                            style:
                                TextStyle(color: Colors.grey, fontSize: 16))),
                ],
              );
            }),
      ),
    );
  }

  Widget _buildSummaryCard(
      {required String title,
      required String value,
      required IconData icon,
      required Color color}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                Text(value,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
