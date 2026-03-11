import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../leave/domain/worker_leave_model.dart';
import '../domain/worker_attendance_model.dart';

class WorkerAttendanceCalendar extends ConsumerStatefulWidget {
  const WorkerAttendanceCalendar({super.key});

  @override
  ConsumerState<WorkerAttendanceCalendar> createState() =>
      _WorkerAttendanceCalendarState();
}

class _WorkerAttendanceCalendarState
    extends ConsumerState<WorkerAttendanceCalendar> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final worker = ref.watch(authProvider).value;

    if (worker == null) {
      return const Scaffold(
        body: Center(child: Text('Please log in')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Attendance'),
      ),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<WorkerAttendanceModel>('workerAttendanceBox').listenable(),
        builder: (context, Box<WorkerAttendanceModel> attendanceBox, _) {
          return ValueListenableBuilder(
              valueListenable:
                  Hive.box<WorkerLeaveModel>('workerLeavesBox').listenable(),
              builder: (context, Box<WorkerLeaveModel> leaveBox, _) {
                final myAttendance = attendanceBox.values
                    .where((a) => a.workerId == worker.id)
                    .toList();
                final myLeaves = leaveBox.values
                    .where((l) =>
                        l.workerId == worker.id && l.status == 'Approved')
                    .toList();

                return Column(
                  children: [
                    TableCalendar(
                      firstDay: DateTime.utc(2020, 1, 1),
                      lastDay: DateTime.utc(2030, 12, 31),
                      focusedDay: _focusedDay,
                      calendarFormat: _calendarFormat,
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDay, day),
                      onDaySelected: (selectedDay, focusedDay) {
                        setState(() {
                          _selectedDay = selectedDay;
                          _focusedDay = focusedDay;
                        });
                      },
                      onFormatChanged: (format) {
                        setState(() {
                          _calendarFormat = format;
                        });
                      },
                      onPageChanged: (focusedDay) {
                        _focusedDay = focusedDay;
                      },
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: Colors.blue[300],
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: const BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                      ),
                      calendarBuilders: CalendarBuilders(
                        defaultBuilder: (context, day, focusedDay) {
                          // 1. Check Present
                          final isPresent =
                              myAttendance.any((a) => isSameDay(a.date, day));
                          if (isPresent) {
                            return _buildMarker(
                                day, Colors.green, Colors.green[100]!);
                          }

                          // 2. Check Leave
                          final isLeave = myLeaves.any((l) =>
                              day.isAfter(l.fromDate
                                  .subtract(const Duration(days: 1))) &&
                              day.isBefore(
                                  l.toDate.add(const Duration(days: 1))));
                          if (isLeave) {
                            return _buildMarker(
                                day, Colors.orange, Colors.orange[100]!);
                          }

                          // 3. Check Absent (Past date, not today, not present, not leave)
                          final isPast = day.isBefore(DateTime.now());
                          // Normalize check to ignore time for today
                          final isToday = isSameDay(day, DateTime.now());

                          if (isPast && !isToday && day.weekday != 7) {
                            // Assuming Sunday (7) is holiday, so no Red dot.
                            return _buildMarker(
                                day, Colors.red, Colors.red[100]!);
                          }

                          return null;
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    Expanded(
                      child: _selectedDay != null
                          ? _buildDayDetails(
                              myAttendance, myLeaves, _selectedDay!)
                          : _buildMonthSummary(myAttendance, myLeaves),
                    ),
                  ],
                );
              });
        },
      ),
    );
  }

  Widget _buildMarker(DateTime day, Color borderColor, Color bgColor) {
    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Center(
        child: Text(
          '${day.day}',
          style: TextStyle(color: borderColor.withBlue(50)), // Darker shade
        ),
      ),
    );
  }

  Widget _buildDayDetails(List<WorkerAttendanceModel> attendance,
      List<WorkerLeaveModel> leaves, DateTime day) {
    WorkerAttendanceModel? dayAttendance;

    try {
      dayAttendance = attendance.firstWhere(
        (a) => isSameDay(a.date, day),
      );
    } catch (e) {
      // No attendance
    }

    WorkerLeaveModel? dayLeave;
    try {
      dayLeave = leaves.firstWhere(
        (l) =>
            day.isAfter(l.fromDate.subtract(const Duration(days: 1))) &&
            day.isBefore(l.toDate.add(const Duration(days: 1))),
      );
    } catch (e) {
      // No leave
    }

    if (dayAttendance == null && dayLeave == null) {
      // Check if Absent (Past + Not Today)
      final isPast = day.isBefore(DateTime.now());
      final isToday = isSameDay(day, DateTime.now());

      if (isPast && !isToday && day.weekday != 7) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.close, size: 60, color: Colors.red[400]),
              const SizedBox(height: 16),
              Text(
                'Absent on ${DateFormat('dd MMM yyyy').format(day)}',
                style: TextStyle(color: Colors.red[600], fontSize: 18),
              ),
            ],
          ),
        );
      }

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_note, size: 60, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No record for ${DateFormat('dd MMM yyyy').format(day)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (dayLeave != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              DateFormat('EEEE, MMMM d, y').format(day),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _buildDetailRow(
              icon: Icons.calendar_today,
              label: 'Leave Type',
              value: dayLeave.leaveType,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              icon: Icons.info_outline,
              label: 'Reason',
              value: dayLeave.reason,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            _buildDetailRow(
              icon: Icons.check_circle,
              label: 'Status',
              value: 'ON LEAVE (Approved)',
              color: Colors.green,
            ),
          ],
        ),
      );
    }

    // Attendance is Present
    var workedHours = dayAttendance!.totalHours;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('EEEE, MMMM d, y').format(day),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          _buildDetailRow(
            icon: Icons.login,
            label: 'Check In',
            value: DateFormat('hh:mm a').format(dayAttendance.loginTime),
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.logout,
            label: 'Check Out',
            value: dayAttendance.logoutTime != null
                ? DateFormat('hh:mm a').format(dayAttendance.logoutTime!)
                : 'Not logged out yet',
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.timer,
            label: 'Hours Worked',
            value: '${workedHours.toStringAsFixed(1)} hours',
            color: Colors.blue,
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            icon: Icons.check_circle,
            label: 'Status',
            value: dayAttendance.status.toUpperCase(),
            color: dayAttendance.status == 'Present'
                ? Colors.green
                : Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMonthSummary(
      List<WorkerAttendanceModel> attendance, List<WorkerLeaveModel> leaves) {
    final monthStart = DateTime(_focusedDay.year, _focusedDay.month, 1);
    final monthEnd = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);

    final monthAttendance = attendance.where((a) {
      return a.date.isAfter(monthStart.subtract(const Duration(days: 1))) &&
          a.date.isBefore(monthEnd.add(const Duration(days: 1)));
    }).toList();

    // Count leaves in this month
    // Slightly complex as leaves span ranges
    // For simplicity, count distinct days in this month covered by approved leaves
    int leaveDaysCount = 0;
    // Iterate days of month
    for (int i = 1; i <= monthEnd.day; i++) {
      final day = DateTime(_focusedDay.year, _focusedDay.month, i);
      if (leaves.any((l) =>
          day.isAfter(l.fromDate.subtract(const Duration(days: 1))) &&
          day.isBefore(l.toDate.add(const Duration(days: 1))))) {
        leaveDaysCount++;
      }
    }

    final presentDays =
        monthAttendance.where((a) => a.status == 'Present').length;
    final totalHours = monthAttendance.fold<double>(0, (sum, a) {
      return sum + a.totalHours;
    });

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary for ${DateFormat('MMMM yyyy').format(_focusedDay)}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Card(
                  color: Colors.green[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.event_available,
                            size: 32, color: Colors.green[700]),
                        const SizedBox(height: 8),
                        Text(
                          '$presentDays',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text('Present', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Card(
                  color: Colors.orange[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.event_busy,
                            size: 32, color: Colors.orange[700]),
                        const SizedBox(height: 8),
                        Text(
                          '$leaveDaysCount',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text('Leaves', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Card(
                  color: Colors.blue[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.access_time,
                            size: 32, color: Colors.blue[700]),
                        const SizedBox(height: 8),
                        Text(
                          totalHours.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text('Hours', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Legend:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _buildLegendItem(Colors.green, 'Present'),
            _buildLegendItem(Colors.orange, 'Leave'),
            _buildLegendItem(Colors.red, 'Absent'),
          ]),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.3),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
          ),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
