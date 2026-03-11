import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/tool_request_model.dart';
import '../domain/tool_model.dart';
import '../../../services/inventory/inventory_service.dart';

class ToolRequestsScreen extends StatefulWidget {
  final bool isEmbedded;
  const ToolRequestsScreen({super.key, this.isEmbedded = false});

  @override
  State<ToolRequestsScreen> createState() => _ToolRequestsScreenState();
}

class _ToolRequestsScreenState extends State<ToolRequestsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          widget.isEmbedded ? null : AppBar(title: const Text('Tool Requests')),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<ToolRequestModel>('toolRequestsBox').listenable(),
        builder: (context, Box<ToolRequestModel> requestBox, _) {
          final requests = requestBox.values.toList()
            ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

          if (requests.isEmpty) {
            return const Center(child: Text('No tool requests'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.brown.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child:
                                const Icon(Icons.handyman, color: Colors.brown),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(req.toolName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                const SizedBox(height: 4),
                                Text('Requested by: ${req.workerName}'),
                                Text('Reason: ${req.reason}',
                                    style: TextStyle(
                                        color: Colors.grey[600], fontSize: 12)),
                              ],
                            ),
                          ),
                          _buildStatusBadge(req.status),
                        ],
                      ),
                      if (req.status == 'pending') ...[
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () {
                                final updated =
                                    req.copyWith(status: 'rejected');
                                requestBox.put(req.id, updated);
                              },
                              style: TextButton.styleFrom(
                                  foregroundColor: Colors.red),
                              child: const Text('Reject'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: () async {
                                await _handleApproval(requestBox, req);
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white),
                              child: const Text('Approve & Issue'),
                            ),
                          ],
                        )
                      ],
                      if (req.status == 'issued') ...[
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              icon: const Icon(Icons.keyboard_return),
                              label: const Text('Mark Returned'),
                              onPressed: () {
                                _handleReturn(requestBox, req);
                              },
                            )
                          ],
                        )
                      ]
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

  Future<void> _handleApproval(
      Box<ToolRequestModel> box, ToolRequestModel req) async {
    // 1. Find matching tool in inventory (by ID or Name)
    final toolsBox = Hive.box<ToolModel>('toolsInventoryBox');

    ToolModel? tool;
    try {
      if (req.toolId != null) {
        tool = toolsBox.get(req.toolId);
      } else {
        // Fallback: search by name
        tool = toolsBox.values.firstWhere(
            (t) => t.name.toLowerCase() == req.toolName.toLowerCase());
      }
    } catch (_) {}

    if (tool == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tool not found in inventory!')));
      }
      return;
    }

    if (tool.availableQuantity <= 0) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Insufficient stock!')));
      }
      return;
    }

    // 2. Issue Tool (Decrement stock)
    final success = await InventoryService.instance.issueTool(tool.id);
    if (success) {
      // 3. Update Request
      final updated = req.copyWith(
        status: 'issued',
        toolId: tool.id, // Ensure linked
      );
      await box.put(req.id, updated);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Tool Issued')));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to issue tool')));
      }
    }
  }

  Future<void> _handleReturn(
      Box<ToolRequestModel> box, ToolRequestModel req) async {
    if (req.toolId == null) return;

    await InventoryService.instance.returnTool(
        req.toolId!, 'Good'); // Defaulting to Good condition for quick action
    final updated =
        req.copyWith(status: 'returned', returnDate: DateTime.now());
    await box.put(req.id, updated);
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'issued':
        color = Colors.green;
        break;
      case 'returned':
        color = Colors.blue;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style:
            TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 10),
      ),
    );
  }
}
