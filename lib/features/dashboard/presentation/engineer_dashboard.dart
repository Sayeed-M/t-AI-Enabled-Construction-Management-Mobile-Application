import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../tasks/domain/task_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../../../core/widgets/role_guard.dart';
import '../../../../core/widgets/role_based_drawer.dart'; // Import Drawer

// 3. Engineer Specific Widgets (Local for now to ensure isolation)
class EngineerQuickActionGrid extends StatelessWidget {
  const EngineerQuickActionGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 0.9,
      children: [
        _buildAction(context, 'Projects', Icons.business, Colors.blue,
            '/engineerProjects'),
        _buildAction(context, 'Tasks', Icons.check_circle_outline,
            Colors.orange, '/taskBoard'),
        _buildAction(context, 'Generate QR', Icons.qr_code, Colors.purple,
            '/generateQR'), // Reversed Logic
        _buildAction(context, 'Materials', Icons.inventory_2_outlined,
            Colors.brown, '/materialRequests'),
        _buildAction(context, 'Reports', Icons.assignment_outlined,
            Colors.green, '/engineerDailyReport'),
        _buildAction(context, 'Chat', Icons.chat_bubble_outline, Colors.teal,
            '/engineerChat'),
      ],
    );
  }

  Widget _buildAction(BuildContext context, String label, IconData icon,
      Color color, String route) {
    return InkWell(
      onTap: () => Navigator.pushNamed(context, route),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withValues(alpha: 0.1),
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(label,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class EngineerTodayOverview extends ConsumerWidget {
  const EngineerTodayOverview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hive Listenables for real-time simplified stats
    return ValueListenableBuilder(
      valueListenable: Hive.box<TaskModel>('tasksBox').listenable(),
      builder: (context, Box<TaskModel> box, _) {
        final engineer = ref.watch(authProvider).value;
        if (engineer == null) return const SizedBox.shrink();

        final myTasks = box.values
            .where((t) => t.assigneeId == engineer.id && t.status != 'done')
            .length;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Today\'s Overview',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatItem('Pending Tasks', myTasks.toString(),
                      Icons.task_alt, Colors.orange),
                  _buildStatItem('Workers', '12', Icons.group,
                      Colors.blue), // Mock connection to Attendance for now
                  _buildStatItem('Materials', '5', Icons.inventory,
                      Colors.brown), // Mock requests
                ],
              ),
              const Divider(height: 24),
              Row(
                children: [
                  const Icon(Icons.wb_sunny, color: Colors.amber),
                  const SizedBox(width: 8),
                  const Text('Sunny, 28°C'),
                  const Spacer(),
                  const Icon(Icons.lightbulb, color: Colors.purple, size: 16),
                  const SizedBox(width: 4),
                  Expanded(
                      child: Text('Check scheduled concrete pouring.',
                          style:
                              TextStyle(fontSize: 12, color: Colors.grey[700]),
                          overflow: TextOverflow.ellipsis)),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(value,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}

class EngineerDashboard extends ConsumerWidget {
  const EngineerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    if (authState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (authState.hasError) {
      return Scaffold(body: Center(child: Text('Error: ${authState.error}')));
    }

    final currentUser = authState.value;
    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return RoleGuard(
      allowedRoles: const ['engineer', 'admin'],
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        drawer: const RoleBasedDrawer(), // Add Drawer
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Section 1: Header (Updated to include Menu Button for Drawer)
                Row(
                  children: [
                    Builder(
                      builder: (context) => IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () => Scaffold.of(context).openDrawer(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.blue.shade100,
                      child: Text(currentUser.name[0],
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue)),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hello,',
                            style: TextStyle(
                                color: Colors.grey[600], fontSize: 14)),
                        Text(currentUser.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.notifications_none),
                      onPressed: () => Navigator.pushNamed(context,
                          '/engineerNotifications'), // Ensure route exists
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Section 3: Today Overview (Priority over generic actions)
                const EngineerTodayOverview(),
                const SizedBox(height: 24),

                // Section 2: Quick Actions
                Text('Quick Actions',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const EngineerQuickActionGrid(),

                const SizedBox(height: 24),
                // AI / Weather / Misc if additional needed
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0,
          type: BottomNavigationBarType.fixed,
          onTap: (idx) {
            if (idx == 1) Navigator.pushNamed(context, '/engineerProjects');
            if (idx == 2) Navigator.pushNamed(context, '/taskBoard');
            if (idx == 3) {
              Navigator.pushNamed(context,
                  '/profile'); // Ensure shared profile handles engineer
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Home'),
            BottomNavigationBarItem(
                icon: Icon(Icons.business), label: 'Projects'),
            BottomNavigationBarItem(
                icon: Icon(Icons.check_circle), label: 'Tasks'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
