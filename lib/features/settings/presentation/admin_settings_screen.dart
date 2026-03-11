import 'package:flutter/material.dart';
import '../../../../services/backup/backup_service.dart';
import '../../../../core/widgets/custom_button.dart';
import 'package:share_plus/share_plus.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _backupService = BackupService();
  bool _isLoading = false;

  Future<void> _exportData() async {
    setState(() => _isLoading = true);
    try {
      final path = await _backupService.exportBackup();
      if (mounted) {
        // Use share_plus to share the file
        await Share.shareXFiles([XFile(path)], text: 'ConstructorMan Backup');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Export Failed: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _clearData() async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: const Text('Clear All Data?'),
              content: const Text(
                  'This will delete all local users, projects, and tasks. It cannot be undone.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Delete All',
                        style: TextStyle(color: Colors.red))),
              ],
            ));

    if (confirm == true) {
      // In a real app we'd clear Hive boxes here
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data cleared (Simulated)')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ListTile(
            leading: Icon(Icons.settings),
            title: Text('General Settings'),
            subtitle: Text('App theme, language, etc'),
            trailing: Icon(Icons.chevron_right),
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.backup),
            title: Text('Data Backup'),
            subtitle: Text('Export/Import Local Data'),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                CustomButton(
                  text: 'Export Data to JSON',
                  onPressed: _exportData,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Import feature requires file picker')));
                  },
                  icon: const Icon(Icons.upload_file),
                  label: const Text('Import from Backup'),
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Reset Application',
                style: TextStyle(color: Colors.red)),
            onTap: _clearData,
          ),
          const SizedBox(height: 40),
          const Center(
            child: Text(
              'Version 1.0.0+1',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
