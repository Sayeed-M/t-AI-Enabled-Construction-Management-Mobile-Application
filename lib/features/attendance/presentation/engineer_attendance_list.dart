import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../domain/worker_attendance_model.dart';
import '../../worker/domain/worker_model.dart';

class EngineerAttendanceList extends StatefulWidget {
  const EngineerAttendanceList({super.key});

  @override
  State<EngineerAttendanceList> createState() => _EngineerAttendanceListState();
}

class _EngineerAttendanceListState extends State<EngineerAttendanceList> {
  DateTime _selectedDate = DateTime.now();
  String _filterWorkerId = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Worker Attendance'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _selectDate,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(child: _buildAttendanceList()),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[100],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Date: ${DateFormat('EEEE, MMMM d, y').format(_selectedDate)}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ValueListenableBuilder(
            valueListenable: Hive.box<WorkerModel>('workersBox').listenable(),
            builder: (context, Box<WorkerModel> box, _) {
              final workers = box.values.toList();

              return DropdownButtonFormField<String>(
                initialValue: _filterWorkerId,
                decoration: const InputDecoration(
                  labelText: 'Filter by Worker',
                  border: OutlineInputBorder(),
                  fillColor: Colors.white,
                  filled: true,
                ),
                items: [
                  const DropdownMenuItem(
                      value: 'all', child: Text('All Workers')),
                  ...workers.map((worker) {
                    return DropdownMenuItem(
                      value: worker.id.toString(),
                      child: Text(worker.name),
                    );
                  }),
                ],
                onChanged: (val) {
                  setState(() => _filterWorkerId = val!);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceList() {
    return ValueListenableBuilder(
      valueListenable:
          Hive.box<WorkerAttendanceModel>('workerAttendanceBox').listenable(),
      builder: (context, Box<WorkerAttendanceModel> box, _) {
        var attendanceRecords = box.values.where((a) {
          final isSameDate = a.date.year == _selectedDate.year &&
              a.date.month == _selectedDate.month &&
              a.date.day == _selectedDate.day;

          if (!isSameDate) return false;

          if (_filterWorkerId != 'all') {
            return a.workerId.toString() == _filterWorkerId;
          }

          return true;
        }).toList();

        if (attendanceRecords.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_busy, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'No attendance records for this date',
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        // Sort by login time
        attendanceRecords.sort((a, b) => a.loginTime.compareTo(b.loginTime));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: attendanceRecords.length,
          itemBuilder: (context, index) {
            final attendance = attendanceRecords[index];
            final hoursWorked = attendance.totalHours;

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ExpansionTile(
                leading: CircleAvatar(
                  backgroundColor: attendance.status == 'Present'
                      ? Colors.green[100]
                      : Colors.orange[100],
                  child: Icon(
                    attendance.status == 'Present'
                        ? Icons.check
                        : Icons.schedule,
                    color: attendance.status == 'Present'
                        ? Colors.green
                        : Colors.orange,
                  ),
                ),
                title: Text(
                  'Worker ID: ${attendance.workerId}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'In: ${DateFormat('hh:mm a').format(attendance.loginTime)}',
                ),
                trailing: attendance.logoutTime != null
                    ? Chip(
                        label: Text(
                          '${hoursWorked.toStringAsFixed(1)}h',
                          style: const TextStyle(fontSize: 12),
                        ),
                        backgroundColor: Colors.blue[100],
                      )
                    : Chip(
                        label: const Text('Active',
                            style: TextStyle(fontSize: 12)),
                        backgroundColor: Colors.green[100],
                      ),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        _buildDetailRow(
                          icon: Icons.login,
                          label: 'Login',
                          value: DateFormat('hh:mm:ss a')
                              .format(attendance.loginTime),
                        ),
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          icon: Icons.logout,
                          label: 'Logout',
                          value: attendance.logoutTime != null
                              ? DateFormat('hh:mm:ss a')
                                  .format(attendance.logoutTime!)
                              : 'Still working',
                        ),
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          icon: Icons.access_time,
                          label: 'Hours Worked',
                          value: hoursWorked > 0
                              ? '${hoursWorked.toStringAsFixed(2)} hours'
                              : 'In progress',
                        ),
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          icon: Icons.info,
                          label: 'Status',
                          value: attendance.status.toUpperCase(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  void _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }
}
