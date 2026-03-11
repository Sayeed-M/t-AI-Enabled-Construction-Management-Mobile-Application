import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/attendance_model.dart';

class AttendanceCard extends StatelessWidget {
  final AttendanceModel attendance;
  final VoidCallback? onCheckOut;
  final VoidCallback? onDelete;

  const AttendanceCard({
    super.key,
    required this.attendance,
    this.onCheckOut,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPending = attendance.checkOut == null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onLongPress: onDelete,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isPending ? Colors.orange[100] : Colors.green[100],
                    child: Icon(
                      Icons.person,
                      color: isPending ? Colors.orange[800] : Colors.green[800],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Worker ID: ${attendance.workerId}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          DateFormat('MMM d, yyyy').format(attendance.checkIn),
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  if (isPending)
                    TextButton(
                      onPressed: onCheckOut,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: const Text('Check Out'),
                    )
                  else
                    const Icon(Icons.check_circle, color: Colors.green),
                ],
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _TimeInfo(
                    label: 'In',
                    time: attendance.checkIn,
                    icon: Icons.login,
                    color: Colors.green,
                  ),
                  _TimeInfo(
                    label: 'Out',
                    time: attendance.checkOut,
                    icon: Icons.logout,
                    color: Colors.red,
                  ),
                  IconButton(
                    icon: const Icon(Icons.map_outlined, color: Colors.blue),
                    onPressed: () {
                      // Placeholder for map opening
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Loc: ${attendance.gpsLatitude}, ${attendance.gpsLongitude}')),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeInfo extends StatelessWidget {
  final String label;
  final DateTime? time;
  final IconData icon;
  final Color color;

  const _TimeInfo({
    required this.label,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
            Text(
              time != null ? DateFormat('h:mm a').format(time!) : '--:--',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
