import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../tools/domain/tool_request_model.dart';
import '../../../../services/inventory/inventory_service.dart';

class ToolApprovalScreen extends StatefulWidget {
  const ToolApprovalScreen({super.key});

  @override
  State<ToolApprovalScreen> createState() => _ToolApprovalScreenState();
}

class _ToolApprovalScreenState extends State<ToolApprovalScreen> {
  final _inventoryService = InventoryService.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tool Approvals')),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<ToolRequestModel>(InventoryService.toolRequestsBox)
                .listenable(),
        builder: (context, Box<ToolRequestModel> box, _) {
          final requests = box.values
              .where((r) => r.status.toLowerCase() == 'pending')
              .toList();

          if (requests.isEmpty) {
            return const Center(child: Text('No pending tool requests'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return Card(
                child: ListTile(
                  title: Text(request.toolName),
                  subtitle: Text(
                      'Requested by: ${request.workerName}\nReason: ${request.reason}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.check, color: Colors.green),
                        onPressed: () => _approveRequest(request),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => _rejectRequest(request),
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

  Future<void> _approveRequest(ToolRequestModel request) async {
    try {
      if (request.toolId == null) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error: No Tool ID linked')));
        return;
      }

      // Approve and Issue logic
      // Assuming approving means issuing immediately or moving to 'approved' state
      await _inventoryService.approveToolRequest(
          request.id, request.toolId!, request.workerId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Request Approved & Tool Issued')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Future<void> _rejectRequest(ToolRequestModel request) async {
    await _inventoryService.updateToolRequestStatus(request.id, 'rejected');
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Request Rejected')));
    }
  }
}
