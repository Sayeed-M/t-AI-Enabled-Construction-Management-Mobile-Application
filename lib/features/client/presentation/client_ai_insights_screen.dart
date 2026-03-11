import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../projects/domain/project_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class ClientAIInsightsScreen extends ConsumerWidget {
  const ClientAIInsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('AI Insights')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (currentUser) {
          if (currentUser == null) {
            return const Center(child: Text('Please log in first.'));
          }

          return ValueListenableBuilder(
            valueListenable: Hive.box<ProjectModel>('projectsBox').listenable(),
            builder: (context, Box<ProjectModel> box, _) {
              final projects = box.values
                  .where((p) => p.clientId == currentUser.id)
                  .toList();

              if (projects.isEmpty) {
                return const Center(
                    child: Text('No active projects to analyze.'));
              }
              final project = projects.first;

              // 1. Timeline Analysis
              final now = DateTime.now();
              final deadline = project.endDate ??
                  project.estimatedCompletion ??
                  now.add(const Duration(days: 30));
              final daysRemaining = deadline.difference(now).inDays;
              final progress = project.progress; // 0.0 to 1.0

              String timelineTitle = 'Completion Prediction';
              String timelineValue = 'On Track';
              String timelineDesc =
                  'Progress is ${(progress * 100).toInt()}%. Work is proceeding as scheduled.';
              Color timelineColor = Colors.blue;

              if (daysRemaining < 0 && progress < 1.0) {
                timelineValue = 'Delayed by ${daysRemaining.abs()} days';
                timelineDesc =
                    'Project is past deadline. Immediate attention required.';
                timelineColor = Colors.red;
              } else if (progress == 1.0) {
                timelineValue = 'Completed';
                timelineDesc = 'Project finished successfully.';
                timelineColor = Colors.green;
              } else {
                timelineValue =
                    'Est. ${DateFormat('MMM d, y').format(deadline)}';
              }

              // 2. Budget Analysis
              final budgetUsage = project.budget > 0
                  ? project.budgetUsed / project.budget
                  : 0.0;
              String budgetTitle = 'Budget Health';
              String budgetValue = 'Stable';
              String budgetDesc = 'Spending is within allocated limits.';
              Color budgetColor = Colors.green;

              if (budgetUsage > 0.9) {
                budgetTitle = 'Budget Warning';
                budgetValue = 'Critical (${(budgetUsage * 100).toInt()}%)';
                budgetDesc =
                    'You are nearing the budget limit. Review recent expenses.';
                budgetColor = Colors.orange;
              } else if (budgetUsage > 1.0) {
                budgetTitle = 'Budget Overrun';
                budgetValue =
                    'Exceeded by ${(budgetUsage * 100 - 100).toInt()}%';
                budgetColor = Colors.red;
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInsightCard(context, timelineTitle, timelineValue,
                        timelineDesc, Icons.timelapse, timelineColor),
                    _buildInsightCard(context, budgetTitle, budgetValue,
                        budgetDesc, Icons.monetization_on, budgetColor),
                    // Static Simulated Insights (Hard to get real weather/market data without API)
                    _buildInsightCard(
                        context,
                        'Weather Risk',
                        'Clear Week Ahead',
                        'Forecast suggests optimal conditions for outdoor work.',
                        Icons.wb_sunny,
                        Colors.orangeAccent),
                    _buildInsightCard(
                        context,
                        'Material Prices',
                        'Steel +2% (Simulated)',
                        'Market trends indicate a slight rise in steel prices.',
                        Icons.trending_up,
                        Colors.purple),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, String title,
      String highlightedValue, String description, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      shape: BoxShape.circle),
                  child: Icon(icon, color: color)),
              const SizedBox(width: 16),
              Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold))),
            ],
          ),
          const SizedBox(height: 16),
          Text(highlightedValue,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 8),
          Text(description,
              style: TextStyle(color: Colors.grey.shade700, height: 1.4)),
        ],
      ),
    );
  }
}
