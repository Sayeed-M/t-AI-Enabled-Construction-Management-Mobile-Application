import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../domain/worker_leave_model.dart';

class LeaveApprovalScreen extends StatelessWidget {
  const LeaveApprovalScreen({super.key, this.isEmbedded = false});

  final bool isEmbedded;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: isEmbedded ? null : AppBar(title: const Text('Leave Requests')),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<WorkerLeaveModel>('workerLeavesBox').listenable(),
        builder: (context, Box<WorkerLeaveModel> box, _) {
          final pendingLeaves = box.values
              .where((leave) => leave.status == 'pending')
              .toList()
            ..sort(
                (a, b) => a.appliedAt.compareTo(b.appliedAt)); // Oldest first

          if (pendingLeaves.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 60, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('No pending leave requests',
                      style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pendingLeaves.length,
            itemBuilder: (context, index) {
              final leave = pendingLeaves[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(leave.workerName,
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(
                              DateFormat('dd MMM yyyy').format(leave.appliedAt),
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600])),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue[50],
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.blue[100]!),
                            ),
                            child: Text(leave.leaveType,
                                style: TextStyle(
                                    color: Colors.blue[800], fontSize: 12)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${DateFormat('dd MMM').format(leave.fromDate)} - ${DateFormat('dd MMM').format(leave.toDate)}',
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Reason: ${leave.reason}',
                        style: const TextStyle(fontStyle: FontStyle.italic),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          OutlinedButton(
                            onPressed: () =>
                                _updateStatus(context, leave, 'rejected'),
                            style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red),
                            child: const Text('Reject'),
                          ),
                          const SizedBox(width: 12),
                          ElevatedButton(
                            onPressed: () =>
                                _updateStatus(context, leave, 'approved'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Approve'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _updateStatus(
      BuildContext context, WorkerLeaveModel leave, String status) async {
    // Since Hive objects are stored by reference if we got them from box.values,
    // but sometimes it's safer to get it by key or save it back.
    // However, Hive objects extend HiveObject, so we can just call .save() if we modify fields.

    // But WorkerLeaveModel might not extend HiveObject if I didn't set it up that way.
    // Let's check. If it doesn't, we need to put it back in the box using its key/index.
    // Since I don't recall extending HiveObject explicitly in the model definition step (I usually do plain classes),
    // I will find the key and put it back.

    // Wait, the leave object itself in the box loop...
    // Actually, I should just modify the object and `putAt` if I knew the index, or find key.
    // But wait, the better way if not extending HiveObject is:

    final box = Hive.box<WorkerLeaveModel>('workerLeavesBox');

    // We can find the key of this object in the box
    // final key = box.keyAt(box.values.toList().indexOf(leave));
    // This is a bit risky if list changes, but inside the builder it's synchronous-ish.
    // Safer: Search by ID since we gave them UUIDs.

    final index = box.values.toList().indexWhere((l) => l.id == leave.id);
    if (index != -1) {
      final updatedLeave = WorkerLeaveModel(
        id: leave.id,
        workerId: leave.workerId,
        workerName: leave.workerName,
        leaveType: leave.leaveType,
        fromDate: leave.fromDate,
        toDate: leave.toDate,
        reason: leave.reason,
        appliedAt: leave.appliedAt,
        status: status,
        documentUrl: leave.documentUrl,
      );

      await box.putAt(index, updatedLeave);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Request ${status.toUpperCase()}')),
        );
      }
    }
  }
}
