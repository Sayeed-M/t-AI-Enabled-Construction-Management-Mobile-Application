import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../auth/domain/user_model.dart';
import '../../projects/domain/project_model.dart';
import '../../tasks/domain/task_model.dart';

class AdminSettingsScreen extends StatelessWidget {
  const AdminSettingsScreen({super.key});

  Future<void> _resetDatabase(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Database?'),
        content: const Text(
            'This will DELETE ALL DATA (Users, Projects, Tasks, etc.) and cannot be undone.\n\nThe app will restart to Login screen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE EVERYTHING'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      // Clear known boxes
      final boxNames = [
        'usersBox',
        'projectsBox',
        'tasksBox',
        'financeRequestsBox',
        'reportsBox',
        'toolsInventoryBox',
        'materialsInventoryBox',
        'pointsBox',
        'issuesBox',
        // 'authBox' // Maybe keep app settings? No, clear all using Hive.
      ];

      for (final name in boxNames) {
        if (Hive.isBoxOpen(name)) {
          await Hive.box(name).clear();
        }
      }

      // Re-seed admin? Or just let AuthWrapper handle it (usually AuthWrapper expects user).
      // If we clear usersBox, we need to create Admin again or let standard seeding happen.
      // We will perform a "Restart" by pushing to /login, which might re-seed if main() does it.
      // But main() only runs on app start.
      // Let's manually re-seed a basic admin.

      final userBox = Hive.box<UserModel>('usersBox');
      final admin = UserModel(
          id: 1,
          name: 'Admin User',
          role: 'Admin',
          password: '123',
          phoneNumber: 'admin@com',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now());
      await userBox.put(1, admin);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Database Reset. Admin restored.')));
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  void _showStats(BuildContext context) {
    final users = Hive.box<UserModel>('usersBox').length;
    final projects = Hive.box<ProjectModel>('projectsBox').length;
    final tasks = Hive.box<TaskModel>('tasksBox').length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Database Statistics'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Users: $users'),
            Text('Projects: $projects'),
            Text('Tasks: $tasks'),
            Text('Hive Path: ${Hive.box('usersBox').path}'),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Settings')),
      body: ListView(
        children: [
          const ListTile(
            title: Text('Data Management'),
            subtitle: Text('Manage application data storage'),
            leading: Icon(Icons.storage, color: Colors.blue),
          ),
          ListTile(
            title: const Text('Database Statistics'),
            subtitle: const Text('View record counts and storage info'),
            leading: const Icon(Icons.analytics_outlined),
            onTap: () => _showStats(context),
          ),
          ListTile(
            title: const Text('Reset Database'),
            subtitle:
                const Text('Clear all data and reset to Factory Settings'),
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            textColor: Colors.red,
            iconColor: Colors.red,
            onTap: () => _resetDatabase(context),
          ),
          const Divider(),
          const ListTile(
            title: Text('System'),
            leading: Icon(Icons.settings),
          ),
          const ListTile(
            title: Text('App Version'),
            subtitle: Text('v1.0.1 (Production Build)'),
            leading: Icon(Icons.info_outline),
          ),
        ],
      ),
    );
  }
}
