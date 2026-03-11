import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../tasks/domain/task_model.dart';
import '../../projects/domain/project_model.dart';
import '../../materials/domain/material_model.dart';
// FinanceRequestModel is available if we want to calculate actual spending later

import '../../dashboard/presentation/widgets/stats_card.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Analytics & Reports')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCards(),
            const SizedBox(height: 24),
            const Text(
              'Project Performance',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildProjectPerformanceList(),
            const SizedBox(height: 24),
            const Text(
              'Material Requests',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildMaterialStats(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    return ValueListenableBuilder(
      valueListenable: Hive.box<TaskModel>('tasksBox').listenable(),
      builder: (context, Box<TaskModel> taskBox, _) {
        // Task Stats
        final totalTasks = taskBox.length;
        final completed =
            taskBox.values.where((t) => t.status == 'done').length;
        final inProgress =
            taskBox.values.where((t) => t.status == 'inProgress').length;

        return ValueListenableBuilder(
            valueListenable: Hive.box<ProjectModel>('projectsBox').listenable(),
            builder: (context, Box<ProjectModel> projectBox, _) {
              // Financial Stats (Sum of budgets)
              final totalBudget =
                  projectBox.values.fold(0.0, (sum, p) => sum + p.budget);

              return GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.3,
                children: [
                  StatsCard(
                    label: 'Total Tasks',
                    value: '$totalTasks',
                    icon: Icons.task,
                    color: Colors.blue,
                  ),
                  StatsCard(
                    label: 'Completed',
                    value: '$completed',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  StatsCard(
                    label: 'In Progress',
                    value: '$inProgress',
                    icon: Icons.pending_actions,
                    color: Colors.orange,
                  ),
                  StatsCard(
                    label: 'Total Budget',
                    value:
                        '₹${(totalBudget / 100000).toStringAsFixed(1)}L', // Lakhs
                    icon: Icons.attach_money,
                    color: Colors.purple,
                  ),
                ],
              );
            });
      },
    );
  }

  Widget _buildProjectPerformanceList() {
    return ValueListenableBuilder(
      valueListenable: Hive.box<ProjectModel>('projectsBox').listenable(),
      builder: (context, Box<ProjectModel> box, _) {
        if (box.isEmpty) return const Text('No active projects');

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: box.length,
          itemBuilder: (context, index) {
            final project = box.getAt(index);
            if (project == null) return const SizedBox.shrink();

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(project.title,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: project.progress,
                      backgroundColor: Colors.grey[100],
                      color:
                          project.progress == 1.0 ? Colors.green : Colors.blue,
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('${(project.progress * 100).toInt()}%'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMaterialStats(BuildContext context) {
    // Check if box is open, otherwise handle gracefully
    if (!Hive.isBoxOpen('materialRequestsBox')) {
      return const Text('Material data unavailable');
    }

    return ValueListenableBuilder(
        valueListenable:
            Hive.box<MaterialRequestModel>('materialRequestsBox').listenable(),
        builder: (context, Box<MaterialRequestModel> box, _) {
          final pending = box.values
              .where((r) => r.status.toLowerCase() == 'pending')
              .length;
          final approved = box.values
              .where((r) => r.status.toLowerCase() == 'approved')
              .length;
          final rejected = box.values
              .where((r) => r.status.toLowerCase() == 'rejected')
              .length;
          final total = box.values.length;

          if (total == 0) return const Text('No material requests yet');

          final maxVal = (total > 0) ? total.toDouble() : 1.0;

          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildBar(context, 'Pending', pending / maxVal, pending,
                    Colors.orange),
                _buildBar(context, 'Approved', approved / maxVal, approved,
                    Colors.green),
                _buildBar(context, 'Rejected', rejected / maxVal, rejected,
                    Colors.red),
              ],
            ),
          );
        });
  }

  Widget _buildBar(
      BuildContext context, String label, double pct, int value, Color color) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(value.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Container(
          width: 30,
          height: 100 * (pct == 0 ? 0.02 : pct), // Minimum height
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
