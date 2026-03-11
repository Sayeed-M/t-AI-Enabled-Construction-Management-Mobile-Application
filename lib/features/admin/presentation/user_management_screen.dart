import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../auth/domain/user_model.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Engineers'),
            Tab(text: 'Workers'),
            Tab(text: 'Clients'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddUserDialog(context),
        child: const Icon(Icons.person_add),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUserList('Engineer'),
          _buildUserList('Worker'),
          _buildUserList('Client'),
        ],
      ),
    );
  }

  Widget _buildUserList(String roleFilter) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<UserModel>('usersBox').listenable(),
      builder: (context, Box<UserModel> box, _) {
        final users = box.values
            .where((u) => u.role.toLowerCase() == roleFilter.toLowerCase())
            .toList();

        if (users.isEmpty) {
          return Center(
            child: Text('No $roleFilter found.\nTap + to add one.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final user = users[index];
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor:
                      _getRoleColor(user.role).withValues(alpha: 0.2),
                  child: Icon(Icons.person, color: _getRoleColor(user.role)),
                ),
                title: Text(user.name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(user.phoneNumber ?? 'No Phone'),
                trailing: PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete',
                            style: TextStyle(color: Colors.red))),
                  ],
                  onSelected: (val) {
                    if (val == 'edit') {
                      _showAddUserDialog(context, user: user);
                    } else if (val == 'delete') {
                      _confirmDelete(context, box, user.id);
                    }
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getRoleColor(String role) {
    switch (role.toLowerCase()) {
      case 'engineer':
        return Colors.blue;
      case 'worker':
        return Colors.orange;
      case 'client':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _confirmDelete(BuildContext context, Box<UserModel> box, int userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              box.delete(userId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('User deleted')));
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog(BuildContext context, {UserModel? user}) {
    final isEditing = user != null;
    final nameController =
        TextEditingController(text: isEditing ? user.name : '');
    final phoneController =
        TextEditingController(text: isEditing ? user.phoneNumber : '');
    final passController =
        TextEditingController(text: isEditing ? user.password : '');
    String selectedRole = user?.role ??
        (_tabController.index == 0
            ? 'Engineer'
            : _tabController.index == 1
                ? 'Worker'
                : 'Client');
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit User' : 'Add User'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedRole,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: ['Engineer', 'Worker', 'Client']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: isEditing ? null : (val) => selectedRole = val!,
                ),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone'),
                  validator: (v) => v!.isEmpty ? 'Required' : null,
                ),
                TextFormField(
                  controller: passController,
                  decoration: const InputDecoration(labelText: 'Password'),
                  obscureText: true,
                  validator: (v) => v!.isEmpty ? 'Required' : null,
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
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final box = Hive.box<UserModel>('usersBox');
                final newUser = UserModel(
                  id: isEditing
                      ? user.id
                      : DateTime.now().millisecondsSinceEpoch,
                  name: nameController.text,
                  role: selectedRole,
                  password: passController.text, // Normally hash this
                  phoneNumber: phoneController.text,
                  createdAt: isEditing ? user.createdAt : DateTime.now(),
                  updatedAt: DateTime.now(),
                );

                box.put(newUser.id, newUser);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(isEditing ? 'User updated' : 'User added')));
              }
            },
            child: Text(isEditing ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }
}
