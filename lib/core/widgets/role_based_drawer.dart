import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../core/language/language_controller.dart';
import 'role_badge.dart';
import 'language_dropdown.dart';

class RoleBasedDrawer extends ConsumerWidget {
  const RoleBasedDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch state to trigger rebuild on language change
    ref.watch(languageProvider);
    final lang = ref.read(languageProvider.notifier);

    // Get current user from AuthProvider
    final authState = ref.watch(authProvider);
    final user = authState.value;
    final role = user?.role ?? 'Worker';
    final name = user?.name ?? 'Guest';

    return Drawer(
      child: Column(
        children: [
          // Header
          UserAccountsDrawerHeader(
            accountName:
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
            accountEmail: RoleBadge(role: role),
            currentAccountPicture: Hero(
              tag: 'profile_pic',
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'U',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
          ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItems(context, role, lang),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(lang.translate('profile')),
                  onTap: () {
                    Navigator.pop(context);
                    if (role.toLowerCase() == 'engineer') {
                      Navigator.pushNamed(context, '/engineerProfile');
                    } else if (role.toLowerCase() == 'worker') {
                      Navigator.pushNamed(context, '/workerProfile');
                    } else {
                      Navigator.pushNamed(context, '/profile');
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(lang.translate('language')),
                  trailing: const SizedBox(
                    width: 100,
                    child: LanguageDropdown(),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: Text(lang.translate('logout'),
                      style: const TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.pushNamedAndRemoveUntil(
                        context, '/login', (route) => false);
                  },
                ),
              ],
            ),
          ),

          // Version/Footer
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'v1.0.0',
              style: TextStyle(color: Colors.grey[400], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItems(
      BuildContext context, String role, LanguageController lang) {
    switch (role.toLowerCase()) {
      case 'admin':
        return Column(
          children: [
            _item(context, Icons.dashboard, lang.translate('dashboard'),
                '/adminDashboard'),
            _item(context, Icons.people, lang.translate('manage_users'),
                '/userManagement'),
            _item(context, Icons.business, lang.translate('projects'),
                '/projectList'),
            _item(context, Icons.check_circle, lang.translate('approvals'),
                '/materialApprovals'),
            _item(context, Icons.analytics, lang.translate('reports'),
                '/adminReports'),
            _item(context, Icons.settings, lang.translate('settings'),
                '/adminSettings'),
          ],
        );
      case 'engineer':
        return Column(
          children: [
            _item(context, Icons.dashboard, lang.translate('dashboard'),
                '/engineerDashboard'),
            _item(context, Icons.business, 'My Projects', '/engineerProjects'),
            _item(context, Icons.task, 'Task Board', '/taskBoard'),
            _item(context, Icons.assignment, lang.translate('site_reports'),
                '/engineerDailyReport'), // Direct link to create? or list?
            _item(context, Icons.build, lang.translate('material_request'),
                '/materialRequests'),
            _item(context, Icons.report_problem, lang.translate('issues'),
                '/engineerIssues'),
          ],
        );
      case 'client':
        return Column(
          children: [
            _item(context, Icons.dashboard, lang.translate('dashboard'),
                '/clientDashboard'),
            _item(context, Icons.pie_chart, 'Project Progress',
                '/clientProgress'),
            _item(
                context, Icons.folder, lang.translate('files'), '/clientFiles'),
            _item(context, Icons.check, 'Approvals', '/clientApprovals'),
            _item(context, Icons.message, 'Messages', '/clientMessages'),
          ],
        );
      case 'worker':
        return Column(
          children: [
            _item(context, Icons.dashboard, lang.translate('dashboard'),
                '/workerDashboard'),
            _item(context, Icons.qr_code, lang.translate('attendance'),
                '/attendanceScan'),
            _item(context, Icons.list, 'My Tasks', '/workerTasks'),
            _item(context, Icons.history, 'Attendance History',
                '/attendanceHistory'),
            _item(context, Icons.safety_check,
                lang.translate('safety_checklist'), '/safetyChecklist'),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _item(
      BuildContext context, IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // Close drawer
        // Handle routes that might not exist yet gracefully or just push
        if (route.isNotEmpty) {
          Navigator.pushNamed(context, route);
        }
      },
    );
  }
}
