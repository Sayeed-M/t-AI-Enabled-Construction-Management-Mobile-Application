import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../auth/domain/user_model.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';

class UserDetailScreen extends StatefulWidget {
  final UserModel user;
  const UserDetailScreen({super.key, required this.user});

  @override
  State<UserDetailScreen> createState() => _UserDetailScreenState();
}

class _UserDetailScreenState extends State<UserDetailScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _passwordCtrl;
  late String _role;
  bool _isEditing = false;
  final _roles = ['Admin', 'Engineer', 'Worker', 'Client'];

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.user.name);
    _passwordCtrl = TextEditingController(text: widget.user.password);
    _role = widget.user.role;
  }

  Future<void> _updateUser() async {
    final box = Hive.box<UserModel>('usersBox');
    final updatedUser = UserModel(
      id: widget.user.id,
      name: _nameCtrl.text,
      role: _role,
      password: _passwordCtrl.text,
      createdAt: widget.user.createdAt,
      updatedAt: DateTime.now(),
    );

    await box.put(widget.user.id, updatedUser);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User updated')),
      );
      setState(() => _isEditing = false);
    }
  }

  Future<void> _deleteUser() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${widget.user.name}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      final box = Hive.box<UserModel>('usersBox');
      await box.delete(widget.user.id);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit User' : widget.user.name),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          ),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteUser,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.blue.shade100,
              child: Text(
                widget.user.name[0].toUpperCase(),
                style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue),
              ),
            ),
            const SizedBox(height: 24),
            CustomTextField(
              label: 'Name',
              controller: _nameCtrl,
              readOnly: !_isEditing,
            ),
            const SizedBox(height: 16),
            if (_isEditing)
              DropdownButtonFormField<String>(
                initialValue: _role,
                items: _roles
                    .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                    .toList(),
                onChanged: (val) => setState(() => _role = val!),
                decoration: InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.grey[100],
                ),
              )
            else
              CustomTextField(
                label: 'Role',
                controller:
                    TextEditingController(text: _role), // Dummy controller
                readOnly: true,
              ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Password',
              controller: _passwordCtrl,
              readOnly: !_isEditing,
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (!_isEditing)
              ListTile(
                title: const Text('Created At'),
                subtitle: Text(DateFormat('yyyy-MM-dd HH:mm')
                    .format(widget.user.createdAt)),
                leading: const Icon(Icons.calendar_today),
              ),
            const SizedBox(height: 32),
            if (_isEditing)
              CustomButton(text: 'Save Changes', onPressed: _updateUser),
          ],
        ),
      ),
    );
  }
}
