import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../domain/tool_model.dart';
import '../../../services/inventory/inventory_service.dart';

class ToolInventoryScreen extends StatefulWidget {
  const ToolInventoryScreen({super.key});

  @override
  State<ToolInventoryScreen> createState() => _ToolInventoryScreenState();
}

class _ToolInventoryScreenState extends State<ToolInventoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _condition = 'Good';

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showAddToolDialog(BuildContext context, {ToolModel? tool}) {
    final isEditing = tool != null;
    if (isEditing) {
      _nameController.text = tool.name;
      _quantityController.text = tool.totalQuantity.toString();
      _descriptionController.text = tool.description;
      _condition = tool.condition;
    } else {
      _nameController.clear();
      _quantityController.clear();
      _descriptionController.clear();
      _condition = 'Good';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit Tool' : 'Add New Tool'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Tool Name'),
                  validator: (value) =>
                      value == null || value.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _quantityController,
                  decoration:
                      const InputDecoration(labelText: 'Total Quantity'),
                  keyboardType: TextInputType.number,
                  validator: (value) => int.tryParse(value ?? '') == null
                      ? 'Enter a number'
                      : null,
                ),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                DropdownButtonFormField<String>(
                  initialValue: _condition,
                  decoration: const InputDecoration(labelText: 'Condition'),
                  items: ['New', 'Good', 'Fair', 'Damaged']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (val) => setState(() => _condition = val!),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final qty = int.parse(_quantityController.text);

                final newTool = ToolModel(
                  id: isEditing ? tool.id : const Uuid().v4(),
                  name: _nameController.text,
                  totalQuantity: qty,
                  availableQuantity: isEditing
                      ? (tool.availableQuantity + (qty - tool.totalQuantity))
                          .clamp(0, qty)
                      : qty, // All available initially
                  description: _descriptionController.text,
                  condition: _condition,
                );

                await InventoryService.instance.addTool(newTool);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: Text(isEditing ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tool Inventory')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddToolDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<ToolModel>('toolsInventoryBox').listenable(),
        builder: (context, Box<ToolModel> box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Text(
                'No tools in inventory.\nTap + to add.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          final tools = box.values.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tools.length,
            itemBuilder: (context, index) {
              final tool = tools[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: tool.availableQuantity > 0
                        ? Colors.green.shade100
                        : Colors.red.shade100,
                    child: Icon(Icons.handyman,
                        color: tool.availableQuantity > 0
                            ? Colors.green
                            : Colors.red),
                  ),
                  title: Text(tool.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'Available: ${tool.availableQuantity} / ${tool.totalQuantity}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _showAddToolDialog(context, tool: tool),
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
