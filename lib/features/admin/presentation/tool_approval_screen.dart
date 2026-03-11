import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../tools/domain/tool_request_model.dart';

class ToolApprovalScreen extends StatelessWidget {
  const ToolApprovalScreen({super.key});

  Future<void> _approveRequest(
      BuildContext context, ToolRequestModel request) async {
    final box = Hive.box<ToolRequestModel>('toolRequestsBox');
    final updatedRequest = request.copyWith(status: 'approved');
    await box.put(request.id, updatedRequest);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tool request approved')),
      );
    }
  }

  Future<void> _rejectRequest(
      BuildContext context, ToolRequestModel request) async {
    final box = Hive.box<ToolRequestModel>('toolRequestsBox');
    final updatedRequest = request.copyWith(status: 'rejected');
    await box.put(request.id, updatedRequest);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tool request rejected')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tool Approval'),
        backgroundColor: Colors.blue,
      ),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<ToolRequestModel>('toolRequestsBox').listenable(),
        builder: (context, Box<ToolRequestModel> box, _) {
          final pendingRequests = box.values
              .where((request) => request.status == 'pending')
              .toList()
            ..sort((a, b) => a.requestedAt.compareTo(b.requestedAt));

          if (pendingRequests.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 64, color: Colors.green),
                  SizedBox(height: 16),
                  Text(
                    'No Pending Tool Requests',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'All tool requests have been processed',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: pendingRequests.length,
            itemBuilder: (context, index) {
              final request = pendingRequests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.build, color: Colors.orange),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              request.toolName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              request.status.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Requested by: ${request.workerName}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      if (request.projectId != null)
                        Text(
                          'Project ID: ${request.projectId}',
                          style:
                              const TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      const SizedBox(height: 4),
                      Text(
                        'Reason: ${request.reason}',
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Date: ${request.requestedAt.toString().split(' ')[0]}',
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () =>
                                  _approveRequest(context, request),
                              icon: const Icon(Icons.check),
                              label: const Text('Approve'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _rejectRequest(context, request),
                              icon: const Icon(Icons.close),
                              label: const Text('Reject'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                foregroundColor: Colors.white,
                              ),
                            ),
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
}
