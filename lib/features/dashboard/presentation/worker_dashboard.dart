import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../timer/presentation/worker_timer_widget.dart';

class WorkerDashboard extends ConsumerWidget {
  const WorkerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Current User - Mock or from Auth
    final user = ref.watch(authProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: Text('Worker: ${user?.name ?? "Guest"}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Worker only notifications
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No new notifications')));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authProvider.notifier).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'My Work Portal',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            // [NEW] Active Work Timer
            const WorkerTimerWidget(),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  // Modified: Scan QR instead of Show QR
                  _buildDashboardItem(
                    context,
                    'Scan & Start', // Reversed Logic
                    Icons.qr_code_scanner,
                    Colors.purple,
                    '/scanQR',
                  ),
                  _buildDashboardItem(
                    context,
                    'Attendance Cal',
                    Icons.calendar_month,
                    Colors.indigo,
                    '/workerAttendanceCalendar',
                  ),
                  _buildDashboardItem(
                    context,
                    'My Tasks',
                    Icons.task_alt,
                    Colors.blue,
                    '/workerTasks',
                  ),
                  _buildDashboardItem(
                    context,
                    'Apply Leave',
                    Icons.calendar_today_outlined,
                    Colors.redAccent,
                    '/workerLeave',
                  ),
                  _buildDashboardItem(
                    context,
                    'My Wages',
                    Icons.attach_money,
                    Colors.green,
                    '/workerWages',
                  ),
                  _buildDashboardItem(
                    context,
                    'Safety Center',
                    Icons.health_and_safety,
                    Colors.orange,
                    '/workerSafety',
                  ),
                  _buildDashboardItem(
                    context,
                    'My Profile',
                    Icons.person,
                    Colors.teal,
                    '/workerProfile',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardItem(BuildContext context, String title, IconData icon,
      Color color, String route) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, route),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor:
                  color.withValues(alpha: 0.2), // Deprecated fix later
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
