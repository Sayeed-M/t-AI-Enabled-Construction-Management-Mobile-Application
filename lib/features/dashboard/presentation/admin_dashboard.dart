import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/widgets/dashboard_card.dart';
import '../../../../core/widgets/role_based_drawer.dart';
import '../../../../core/language/language_controller.dart';
import '../../auth/domain/user_model.dart';
import '../../tasks/domain/task_model.dart';
import '../../projects/domain/project_model.dart';
import '../../company/domain/company_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Watch language
    ref.watch(languageProvider);
    final lang = ref.read(languageProvider.notifier);

    // Get Current Admin Name
    // Get Current Admin Name
    final authState = ref.watch(authProvider);

    if (authState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (authState.hasError) {
      return Scaffold(body: Center(child: Text('Error: ${authState.error}')));
    }

    final adminUser = authState.value;

    if (adminUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Using Hive listeners to update stats in real-time
    return Scaffold(
      appBar: AppBar(
        title:
            Text('${lang.translate('admin')} ${lang.translate('dashboard')}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () =>
                Navigator.pushNamed(context, '/adminNotifications'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),
      drawer: const RoleBasedDrawer(),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<CompanyModel>('companyBox').listenable(),
        builder: (context, Box<CompanyModel> companyBox, _) {
          final company = companyBox.get('main_company');
          final companyName = company?.name ?? 'My Construction Company';
          final isSetupCompleted = company?.isSetupCompleted ?? false;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // "Complete Setup" Banner
                if (!isSetupCompleted)
                  Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade100,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade300),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: Colors.orange),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Company setup is pending. Complete it for full features.',
                            style: TextStyle(color: Colors.orange.shade900),
                          ),
                        ),
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/companySetup'),
                          child: const Text('Complete Setup'),
                        ),
                      ],
                    ),
                  ),

                // Welcome Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
                        backgroundColor: theme.colorScheme.primary,
                        child: Text(
                          adminUser.name.isNotEmpty
                              ? adminUser.name[0].toUpperCase()
                              : 'A',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome, ${adminUser.name}',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              companyName, // Show Company Name here
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer
                                    .withValues(alpha: 0.8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'Overview of all site operations',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Stats Grid
                _buildLiveStats(context),

                const SizedBox(height: 24),

                // Quick Actions Title
                Text(
                  'Quick Actions',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Navigation Grid
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    DashboardCard(
                      title: lang.translate('manage_users'),
                      icon: Icons.people_outline,
                      subtitle: 'Staff & Clients',
                      onTap: () =>
                          Navigator.pushNamed(context, '/userManagement'),
                    ),
                    DashboardCard(
                      title: lang.translate('projects'),
                      icon: Icons.business_outlined,
                      subtitle: 'Active Sites',
                      onTap: () => Navigator.pushNamed(context, '/projectList'),
                    ),
                    DashboardCard(
                      title: 'Notifications',
                      icon: Icons.notifications,
                      subtitle: 'Send Alerts',
                      onTap: () =>
                          Navigator.pushNamed(context, '/adminNotifications'),
                    ),
                    DashboardCard(
                      title: lang.translate('settings'),
                      icon: Icons.settings_outlined,
                      subtitle: 'Backup & Restore',
                      onTap: () =>
                          Navigator.pushNamed(context, '/adminSettings'),
                    ),
                    DashboardCard(
                      title: 'Assign Engineers',
                      icon: Icons.assignment_ind_outlined,
                      subtitle: 'Project Staffing',
                      onTap: () =>
                          Navigator.pushNamed(context, '/assignEngineer'),
                    ),
                    DashboardCard(
                      title: 'Finance',
                      icon: Icons.attach_money,
                      subtitle: 'Budget Overview',
                      onTap: () =>
                          Navigator.pushNamed(context, '/financialOverview'),
                    ),
                    DashboardCard(
                      title: 'Approvals',
                      icon: Icons.fact_check_outlined,
                      subtitle: 'Materials & Tools',
                      onTap: () => Navigator.pushNamed(
                          context, '/unifiedApprovals'), // Or handle separate
                    ),
                    DashboardCard(
                      title: 'Tool Approvals',
                      icon: Icons.build_circle_outlined,
                      subtitle: 'Tool Requests',
                      onTap: () =>
                          Navigator.pushNamed(context, '/toolApproval'),
                    ),
                    DashboardCard(
                      title: 'Worker Requests',
                      icon: Icons.work_outline,
                      subtitle: 'Leave/Advance',
                      onTap: () => Navigator.pushNamed(
                          context, '/workerRequestApproval'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLiveStats(BuildContext context) {
    return Row(
      children: [
        Expanded(
            child: _buildStatItem(
                context,
                'Projects',
                Hive.box<ProjectModel>('projectsBox').listenable(),
                (box) => box.length.toString(),
                Colors.blue)),
        const SizedBox(width: 12),
        Expanded(
            child: _buildStatItem(
                context,
                'Users',
                Hive.box<UserModel>('usersBox').listenable(),
                (box) => box.length.toString(),
                Colors.orange)),
        const SizedBox(width: 12),
        Expanded(
            child: _buildStatItem(
                context,
                'Tasks',
                Hive.box<TaskModel>('tasksBox').listenable(),
                (box) => box.length.toString(),
                Colors.green)),
      ],
    );
  }

  Widget _buildStatItem(BuildContext context, String label,
      ValueListenable listenable, String Function(Box) getValue, Color color) {
    return ValueListenableBuilder(
        valueListenable: listenable,
        builder: (context, box, _) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2))
                ]),
            child: Column(
              children: [
                Text(getValue(box as Box),
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: color)),
                const SizedBox(height: 4),
                Text(label,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600))
              ],
            ),
          );
        });
  }
}
