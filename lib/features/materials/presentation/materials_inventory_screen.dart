import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../domain/material_inventory_model.dart';
import '../../../services/inventory/inventory_service.dart';

class MaterialsInventoryScreen extends StatefulWidget {
  const MaterialsInventoryScreen({super.key});

  @override
  State<MaterialsInventoryScreen> createState() =>
      _MaterialsInventoryScreenState();
}

class _MaterialsInventoryScreenState extends State<MaterialsInventoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _stockController = TextEditingController();
  final _unitController = TextEditingController();
  final _costController = TextEditingController();
  final _reorderController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _stockController.dispose();
    _unitController.dispose();
    _costController.dispose();
    _reorderController.dispose();
    super.dispose();
  }

  void _showAddDialog(BuildContext context, {MaterialInventoryModel? item}) {
    final isEditing = item != null;
    if (isEditing) {
      _nameController.text = item.name;
      _categoryController.text = item.category;
      _stockController.text = item.currentStock.toString();
      _unitController.text = item.unit;
      _costController.text = item.costPerUnit.toString();
      _reorderController.text = item.reorderLevel.toString();
    } else {
      _nameController.clear();
      _categoryController.clear();
      _stockController.clear();
      _unitController.clear();
      _costController.clear();
      _reorderController.clear();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit Material' : 'Add Material'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Material Name'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: _categoryController,
                  decoration: const InputDecoration(
                      labelText: 'Category (e.g., Cement)'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockController,
                        decoration:
                            const InputDecoration(labelText: 'Current Stock'),
                        keyboardType: TextInputType.number,
                        validator: (v) =>
                            double.tryParse(v ?? '') == null ? 'Invalid' : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _unitController,
                        decoration: const InputDecoration(
                            labelText: 'Unit (e.g., Bags)'),
                      ),
                    ),
                  ],
                ),
                TextFormField(
                  controller: _reorderController,
                  decoration: const InputDecoration(labelText: 'Reorder Level'),
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      double.tryParse(v ?? '') == null ? 'Invalid' : null,
                ),
                TextFormField(
                  controller: _costController,
                  decoration:
                      const InputDecoration(labelText: 'Cost Per Unit (₹)'),
                  keyboardType: TextInputType.number,
                  validator: (v) =>
                      double.tryParse(v ?? '') == null ? 'Invalid' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final newItem = MaterialInventoryModel(
                    id: isEditing ? item.id : const Uuid().v4(),
                    name: _nameController.text,
                    category: _categoryController.text,
                    currentStock: double.parse(_stockController.text),
                    unit: _unitController.text,
                    reorderLevel: double.parse(_reorderController.text),
                    costPerUnit: double.parse(_costController.text),
                    lastUpdated: DateTime.now(),
                  );

                  await InventoryService.instance.addMaterial(newItem);
                  if (context.mounted) Navigator.pop(context);
                }
              },
              child: Text(isEditing ? 'Update' : 'Add')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Material Inventory')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<MaterialInventoryModel>('materialsInventoryBox')
                .listenable(),
        builder: (context, Box<MaterialInventoryModel> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text('No materials in inventory'));
          }
          final items = box.values.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final isLowStock = item.currentStock <= item.reorderLevel;

              return Card(
                elevation: 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor:
                        isLowStock ? Colors.red.shade100 : Colors.blue.shade100,
                    child: Icon(Icons.inventory_2,
                        color: isLowStock ? Colors.red : Colors.blue),
                  ),
                  title: Text(item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      'Stock: ${item.currentStock} ${item.unit} | Category: ${item.category}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLowStock)
                        const Tooltip(
                          message: 'Low Stock',
                          child:
                              Icon(Icons.warning_amber, color: Colors.orange),
                        ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () => _showAddDialog(context, item: item),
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
