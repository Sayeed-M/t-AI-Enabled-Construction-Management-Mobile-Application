import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../domain/material_model.dart';
import '../../auth/domain/user_model.dart';

class CreateMaterialRequestScreen extends StatefulWidget {
  const CreateMaterialRequestScreen({super.key});

  @override
  State<CreateMaterialRequestScreen> createState() =>
      _CreateMaterialRequestScreenState();
}

class _CreateMaterialRequestScreenState
    extends State<CreateMaterialRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemNameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _unit = 'pcs';
  String _priority = 'Medium';
  DateTime _requiredDate = DateTime.now().add(const Duration(days: 1));

  final List<String> _priorities = ['Low', 'Medium', 'High', 'Critical'];
  final List<String> _units = [
    'pcs',
    'kg',
    'bags',
    'liters',
    'meters'
  ]; // Common units

  @override
  void dispose() {
    _itemNameController.dispose();
    _quantityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (_formKey.currentState!.validate()) {
      final userBox = Hive.box<UserModel>('usersBox');
      // Engineer ID - In real app, get from Auth Provider
      final engineer = userBox.values.firstWhere(
          (u) =>
              u.role.toLowerCase() == 'engineer' ||
              u.role.toLowerCase() == 'admin',
          orElse: () => UserModel(
              id: 1,
              name: 'Engineer',
              role: 'Engineer',
              password: '',
              createdAt: DateTime.now(),
              updatedAt: DateTime.now()));

      final newRequest = MaterialRequestModel(
        id: DateTime.now().millisecondsSinceEpoch, // Simple ID generation
        itemName: _itemNameController.text.trim(),
        quantity: int.parse(_quantityController.text.trim()),
        unit: _unit,
        status: 'Pending',
        projectId: 1, // Default/Mock Project ID
        requesterId: engineer.id,
        createdAt: DateTime.now(),
        requiredDate: _requiredDate,
        priority: _priority,
        description: _descriptionController.text.trim(),
      );

      final box = Hive.box<MaterialRequestModel>('materialRequestsBox');
      await box.add(newRequest);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Request submitted successfully!')),
        );
        Navigator.pop(context);
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _requiredDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _requiredDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Material Request')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _itemNameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.build),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        border: OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (int.tryParse(val) == null) return 'Invalid number';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: DropdownButtonFormField<String>(
                      initialValue: _unit,
                      decoration: const InputDecoration(
                        labelText: 'Unit',
                        border: OutlineInputBorder(),
                      ),
                      items: _units
                          .map(
                              (u) => DropdownMenuItem(value: u, child: Text(u)))
                          .toList(),
                      onChanged: (val) => setState(() => _unit = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _priority,
                decoration: const InputDecoration(
                  labelText: 'Priority',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.flag),
                ),
                items: _priorities
                    .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                    .toList(),
                onChanged: (val) => setState(() => _priority = val!),
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Required Date',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                      '${_requiredDate.day}/${_requiredDate.month}/${_requiredDate.year}'),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description / Notes',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _submitRequest,
                  child: const Text('Submit Request',
                      style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
