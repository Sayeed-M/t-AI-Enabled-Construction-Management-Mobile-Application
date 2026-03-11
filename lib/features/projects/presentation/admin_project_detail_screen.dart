import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../projects/domain/project_model.dart';
import '../data/project_repository.dart';
import 'package:intl/intl.dart';

// Simple provider for specific project - locally scoped typically, but here simplified
final projectProvider =
    FutureProvider.family<ProjectModel?, int>((ref, id) async {
  final repo = ProjectRepository();
  final projects = await repo.getAllProjects();
  try {
    return projects.firstWhere((p) => p.id == id);
  } catch (e) {
    return null;
  }
});

class AdminProjectDetailScreen extends ConsumerStatefulWidget {
  final int projectId;

  const AdminProjectDetailScreen({super.key, required this.projectId});

  @override
  ConsumerState<AdminProjectDetailScreen> createState() =>
      _AdminProjectDetailScreenState();
}

class _AdminProjectDetailScreenState
    extends ConsumerState<AdminProjectDetailScreen> {
  double _progress = 0;

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectProvider(widget.projectId));

    return Scaffold(
      appBar: AppBar(title: const Text('Project Details')),
      body: projectAsync.when(
        data: (project) {
          if (project == null) {
            return const Center(child: Text('Project not found'));
          }

          // Initial progress set only once
          if (_progress == 0 && project.progress > 0) {
            _progress = project.progress;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, project),
                const SizedBox(height: 24),
                _buildProgressSection(context, project),
                const SizedBox(height: 24),
                _buildStatsGrid(context, project),
                const SizedBox(height: 24),
                _buildActionButtons(context),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ProjectModel project) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          project.title,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          project.description,
          style: Theme.of(context)
              .textTheme
              .bodyLarge
              ?.copyWith(color: Colors.grey[700]),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              'Created: ${DateFormat('MMM dd, yyyy').format(project.createdAt)}',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressSection(BuildContext context, ProjectModel project) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Project Progress',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${(_progress * 100).toInt()}%',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.blue)),
            ],
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: _progress,
            backgroundColor: Colors.grey[100],
            color: Colors.blue,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 16),
          const Text('Update Progress:',
              style: TextStyle(fontSize: 12, color: Colors.grey)),
          Slider(
            value: _progress,
            onChanged: (val) {
              setState(() => _progress = val);
            },
            onChangeEnd: (val) async {
              final repo = ProjectRepository();
              final updated =
                  project.copyWith(progress: val, updatedAt: DateTime.now());
              await repo
                  .addProject(updated); // This actually updates if ID exists
              ref.invalidate(projectProvider(widget.projectId));
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context, ProjectModel project) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatItem('Total Tasks', '${project.taskIds.length}',
            Icons.check_circle_outline, Colors.blue),
        _buildStatItem(
            'Days Active',
            '${DateTime.now().difference(project.createdAt).inDays}',
            Icons.timer,
            Colors.orange),
      ],
    );
  }

  Widget _buildStatItem(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(label,
              style:
                  TextStyle(fontSize: 12, color: color.withValues(alpha: 0.8))),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              // Navigation to tasks would happen here
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('View Tasks - Filtered by Project ID')));
            },
            icon: const Icon(Icons.list),
            label: const Text('View Project Tasks'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.attach_file),
            label: const Text('Materials & Documents'),
          ),
        ),
      ],
    );
  }
}
