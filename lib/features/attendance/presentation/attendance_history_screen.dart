import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'attendance_controller.dart';
import 'widgets/attendance_card.dart';

class AttendanceHistoryScreen extends ConsumerWidget {
  const AttendanceHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(attendanceListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance History'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Manual Check-out Logic (Placeholder or navigate to generic scanner)
          // For now, simpler to reuse the scanner screen
          Navigator.pushNamed(context, '/attendanceScan');
        },
        label: const Text('New Scan'),
        icon: const Icon(Icons.qr_code_scanner),
      ),
      body: attendanceAsync.when(
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_toggle_off, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'No attendance records found',
                    style: theme.textTheme.titleMedium?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: list.length,
            itemBuilder: (context, index) {
              final item = list[index];
              return AttendanceCard(
                attendance: item,
                onCheckOut: () async {
                  try {
                    await ref.read(attendanceListProvider.notifier).markCheckOut(item);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Checked out successfully')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                      );
                    }
                  }
                },
                onDelete: () {
                   showDialog(
                    context: context,
                    builder: (cntx) => AlertDialog(
                      title: const Text('Delete Record'),
                      content: const Text('Are you sure you want to delete this entry?'),
                      actions: [
                        TextButton(onPressed: ()=>Navigator.pop(cntx), child: const Text('Cancel')),
                        TextButton(
                          onPressed: (){
                            ref.read(attendanceListProvider.notifier).deleteRecord(item.id);
                            Navigator.pop(cntx);
                          }, 
                          child: const Text('Delete', style: TextStyle(color: Colors.red))
                        ),
                      ],
                    )
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
