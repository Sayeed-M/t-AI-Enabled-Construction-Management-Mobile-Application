import 'package:flutter/material.dart';

/// TEMPORARY STUB - This screen has 15+ model field mismatches
/// Needs complete rewrite to use loginTime/logoutTime instead of checkInTime/checkOutTime
/// See: error_fixing_summary.md for details
class WorkerAttendanceCalendarScreen extends StatelessWidget {
  const WorkerAttendanceCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Calendar'),
        backgroundColor: Colors.blue,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_month, size: 64, color: Colors.indigo),
              SizedBox(height: 16),
              Text(
                'Attendance Calendar',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'This screen is under development',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'The attendance calendar needs to be rewritten\nto match the actual WorkerAttendanceModel structure.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
