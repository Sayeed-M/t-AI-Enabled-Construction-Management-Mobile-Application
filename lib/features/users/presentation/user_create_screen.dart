import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../auth/domain/user_model.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_textfield.dart';

class UserCreateScreen extends StatefulWidget {
  const UserCreateScreen({super.key});

  @override
  State<UserCreateScreen> createState() => _UserCreateScreenState();
}

class _UserCreateScreenState extends State<UserCreateScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController(); // Used as "Username/Email"
  final _passwordCtrl = TextEditingController();
  String _role = 'Worker';
  bool _isLoading = false;

  final _roles = ['Admin', 'Engineer', 'Worker', 'Client'];

  Future<void> _createUser() async {
    if (_nameCtrl.text.isEmpty ||
        _emailCtrl.text.isEmpty ||
        _passwordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final box = Hive.box<UserModel>('usersBox');

      // Basic ID generation
      final newId = box.values.isEmpty ? 1 : box.values.last.id + 1;

      final newUser = UserModel(
        id: newId,
        name: _nameCtrl.text,
        role: _role,
        password: _passwordCtrl.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await box.put(newId, newUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User created successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create User')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CustomTextField(label: 'Full Name', controller: _nameCtrl),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Username / Email',
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Password',
              controller: _passwordCtrl,
              obscureText: true,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _role,
              items: _roles
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (val) => setState(() => _role = val!),
              decoration: InputDecoration(
                labelText: 'Role',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                filled: true,
                fillColor: Colors.grey[100],
              ),
            ),
            const SizedBox(height: 32),
            CustomButton(
              text: 'Create User',
              onPressed: _createUser,
              isLoading: _isLoading,
            ),
          ],
        ),
      ),
    );
  }
}
