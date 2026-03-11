import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/widgets/role_based_drawer.dart';
import '../../../../core/language/language_controller.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import '../../projects/domain/project_model.dart';
import 'package:intl/intl.dart';

class ClientDashboard extends ConsumerWidget {
  const ClientDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(languageProvider);
    final theme = Theme.of(context);

    // Get Current Client
    // Get Current Client
    final authState = ref.watch(authProvider);
    final clientUser = authState.value;

    if (clientUser == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Session Expired',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('Please login to access your dashboard.'),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () =>
                    Navigator.pushReplacementNamed(context, '/login'),
                child: const Text('Go to Login'),
              ),
            ],
          ),
        ),
      );
    }

    // Get Client Projects
    final projectsBox = Hive.box<ProjectModel>('projectsBox');
    final projects =
        projectsBox.values.where((p) => p.clientId == clientUser.id).toList();

    // Use first project or dummy for dashboard display
    final project = projects.isNotEmpty ? projects.first : null;

    // Formatting
    final currencyFormat =
        NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);
    final dateFormat = DateFormat('dd MMM yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Building Journey'),
        actions: [
          IconButton(
              icon: const Icon(Icons.notifications),
              onPressed: () =>
                  Navigator.pushNamed(context, '/clientNotifications')),
        ],
      ),
      drawer: const RoleBasedDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Header Section
            _buildPremiumHeader(context, clientUser, project),
            const SizedBox(height: 24),

            if (project == null)
              const Center(child: Text("No active projects found."))
            else ...[
              // 2. Project Summary Cards
              _buildProjectStatusSection(
                  context, project, currencyFormat, dateFormat),
              const SizedBox(height: 24),

              // 3. Quick Actions Grid
              Text('Explore',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildQuickActionsGrid(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumHeader(
      BuildContext context, UserModel user, ProjectModel? project) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade800, Colors.blue.shade600],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.blue.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                backgroundImage: user.profilePicture != null
                    ? NetworkImage(user.profilePicture!)
                    : null,
                child: user.profilePicture == null
                    ? const Icon(Icons.person, color: Colors.white, size: 28)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Hello, ${user.name.split(' ')[0]}!',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    Text(project?.title ?? 'No Active Project',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
          if (project != null) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildHeaderStat('Completed', '${project.progress.toInt()}%',
                    Icons.trending_up),
                Container(
                    width: 1,
                    height: 30,
                    color: Colors.white.withValues(alpha: 0.3)),
                _buildHeaderStat(
                    'Est. Finish',
                    DateFormat('MMM yyyy').format(project.estimatedCompletion ??
                        DateTime.now().add(const Duration(days: 365))),
                    Icons.calendar_today),
                Container(
                    width: 1,
                    height: 30,
                    color: Colors.white.withValues(alpha: 0.3)),
                _buildHeaderStat('Photos', '12',
                    Icons.photo_library), // Mock photo count for now
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white70, size: 14),
            const SizedBox(width: 4),
            Text(label,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildProjectStatusSection(BuildContext context, ProjectModel project,
      NumberFormat currency, DateFormat date) {
    return Column(
      children: [
        // Progress Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1), blurRadius: 5)
              ]),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Construction Progress',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('${project.progress.toInt()}%',
                      style: TextStyle(
                          color: Colors.blue.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                      value: project.progress / 100,
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade100,
                      color: Colors.blue.shade600)),
              const SizedBox(height: 12),
              Text('Current Phase: Foundation Work',
                  style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 14)), // Dynamic phase logic later
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Budget Teaser
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                    color: Colors.grey.withValues(alpha: 0.1), blurRadius: 5)
              ]),
          child: Row(
            children: [
              Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      shape: BoxShape.circle),
                  child: const Icon(Icons.account_balance_wallet,
                      color: Colors.orange)),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Budget Used',
                      style: TextStyle(color: Colors.grey, fontSize: 12)),
                  Text(
                      '${currency.format(project.budgetUsed)} / ${currency.format(project.budget)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: [
        _buildActionCard(context, 'Timeline', Icons.timeline, Colors.purple,
            '/clientProgress'),
        _buildActionCard(context, 'Site Photos', Icons.photo_camera,
            Colors.pink, '/clientGallery'),
        _buildActionCard(context, 'Budget', Icons.attach_money, Colors.green,
            '/clientBudget'),
        _buildActionCard(context, 'Ask Engineer', Icons.chat_bubble_outline,
            Colors.blue, '/clientMessages'),
        _buildActionCard(context, 'Reports', Icons.assignment, Colors.orange,
            '/clientReports'),
        _buildActionCard(context, 'AI Insights', Icons.auto_awesome,
            Colors.indigo, '/clientAI'),
        _buildActionCard(context, 'Feedback', Icons.feedback_outlined,
            Colors.redAccent, '/clientFeedback'),
        _buildActionCard(context, 'Weather', Icons.cloud_outlined, Colors.cyan,
            '/clientWeather'),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, String title, IconData icon,
      Color color, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2))
          ],
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 28)),
            const SizedBox(height: 12),
            Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
