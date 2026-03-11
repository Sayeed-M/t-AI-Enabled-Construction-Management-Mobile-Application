import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../worker/domain/attendance_model.dart';
import '../../auth/domain/user_model.dart';
import 'widgets/worker_widgets.dart';

class WorkerAttendanceHistoryScreen extends StatelessWidget {
  const WorkerAttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<AttendanceModel>('attendanceBox').listenable(),
        builder: (context, Box<AttendanceModel> box, _) {
          final userBox = Hive.box<UserModel>('usersBox');
          final worker = userBox.values
              .firstWhere((u) => u.role.toLowerCase() == 'worker');

          final history = box.values
              .where((a) => a.workerId == worker.id)
              .toList()
            ..sort(
                (a, b) => b.checkInTime.compareTo(a.checkInTime)); // Descending

          if (history.isEmpty) {
            return const Center(child: Text('No attendance records found.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: history.length,
            itemBuilder: (context, index) {
              return AttendanceCard(attendance: history[index]);
            },
          );
        },
      ),
    );
  }
}
