import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/tool_request_model.dart';
import '../../../services/inventory/inventory_service.dart';

class ToolReturnScreen extends StatelessWidget {
  const ToolReturnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Return Tools')),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<ToolRequestModel>('toolRequestsBox').listenable(),
        builder: (context, Box<ToolRequestModel> box, _) {
          final issuedTools = box.values
              .where((req) => req.status == 'issued')
              .toList()
            ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

          if (issuedTools.isEmpty) {
            return const Center(child: Text('No issued tools pending return'));
          }

          return ListView.builder(
            itemCount: issuedTools.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final req = issuedTools[index];
              return Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.handyman)),
                  title: Text(req.toolName),
                  subtitle: Text(
                      'Held by: ${req.workerName}\nSince: ${req.requestedAt.toString().split('.')[0]}'),
                  trailing: ElevatedButton(
                    onPressed: () => _showReturnDialog(context, box, req),
                    child: const Text('Return'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showReturnDialog(
      BuildContext context, Box<ToolRequestModel> box, ToolRequestModel req) {
    String condition = 'Good';
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Confirm Return'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Mark ${req.toolName} as returned?'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: condition,
                decoration: const InputDecoration(labelText: 'Condition'),
                items: ['Good', 'Fair', 'Damaged', 'Lost']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (val) => setState(() => condition = val!),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () async {
                  if (req.toolId != null) {
                    await InventoryService.instance
                        .returnTool(req.toolId!, condition);
                    final updated = req.copyWith(
                        status: 'returned', returnDate: DateTime.now());
                    await box.put(req.id, updated);
                  } else {
                    // Fallback if no toolId (just update status)
                    final updated = req.copyWith(
                        status: 'returned', returnDate: DateTime.now());
                    await box.put(req.id, updated);
                  }
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text('Refurn'))
          ],
        ),
      ),
    );
  }
}
