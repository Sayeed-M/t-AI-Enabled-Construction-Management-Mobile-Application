import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../projects/domain/project_model.dart';
import '../../projects/domain/milestone_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class ClientProgressScreen extends ConsumerStatefulWidget {
  const ClientProgressScreen({super.key});

  @override
  ConsumerState<ClientProgressScreen> createState() =>
      _ClientProgressScreenState();
}

class _ClientProgressScreenState extends ConsumerState<ClientProgressScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Progress'),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<ProjectModel>('projectsBox').listenable(),
        builder: (context, Box<ProjectModel> box, _) {
          // Get Current Client
          final clientUser = ref.watch(authProvider).value;

          if (clientUser == null) {
            return const Center(child: Text("Please login"));
          }

          final projects = box.values
              .where((p) => p.clientId == clientUser.id || p.clientId == null)
              .toList();

          if (projects.isEmpty) {
            return const Center(child: Text('No projects found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: projects.length,
            itemBuilder: (context, index) {
              final project = projects[index];
              return _buildProjectCard(project);
            },
          );
        },
      ),
    );
  }

  Widget _buildProjectCard(ProjectModel project) {
    final totalMilestones = project.milestones.length;
    final completedMilestones = project.milestones
        .where((m) => m.status.toLowerCase() == 'approved')
        .length;
    final progress = totalMilestones > 0
        ? (completedMilestones / totalMilestones * 100)
        : 0.0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Header
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        project.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        project.location,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _getStatusColor(project.status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    project.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress Bar
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Overall Progress',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${progress.toInt()}%',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress / 100,
                    minHeight: 8,
                    backgroundColor: Colors.grey[200],
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.blue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Milestone Stats
            Row(
              children: [
                _buildStatChip(
                  Icons.flag,
                  'Total: $totalMilestones',
                  Colors.grey,
                ),
                const SizedBox(width: 8),
                _buildStatChip(
                  Icons.check_circle,
                  'Done: $completedMilestones',
                  Colors.green,
                ),
                const SizedBox(width: 8),
                _buildStatChip(
                  Icons.pending,
                  'Pending: ${totalMilestones - completedMilestones}',
                  Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Milestones Timeline
            if (project.milestones.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 12),
              const Text(
                'Milestones',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...project.milestones
                  .map((milestone) => _buildMilestoneItem(milestone)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMilestoneItem(MilestoneModel milestone) {
    final isCompleted = milestone.status.toLowerCase() == 'approved';
    final isPending = milestone.status.toLowerCase() == 'pending';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            isCompleted
                ? Icons.check_circle
                : isPending
                    ? Icons.pending
                    : Icons.cancel,
            color: isCompleted
                ? Colors.green
                : isPending
                    ? Colors.orange
                    : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (milestone.description.isNotEmpty)
                  Text(
                    milestone.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getMilestoneStatusColor(milestone.status),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              milestone.status,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'in progress':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'on hold':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  Color _getMilestoneStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
