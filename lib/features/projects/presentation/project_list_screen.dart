import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'project_controller.dart';

import 'project_detail_screen.dart';

class ProjectListScreen extends ConsumerWidget {
  const ProjectListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectListAsync = ref.watch(projectListProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/createProject'),
        label: const Text('New Project'),
        icon: const Icon(Icons.add),
        backgroundColor: theme.colorScheme.primary, // Orange/Yellow
        foregroundColor: Colors.white,
      ),
      body: projectListAsync.when(
        data: (projects) => projects.isEmpty
            ? Center(
                child: Text(
                  'No projects yet. Add one!',
                  style: theme.textTheme.bodyLarge,
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: projects.length,
                itemBuilder: (context, index) {
                  final project = projects[index];
                  // Design similar to the card in the request description
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: () {
                        // Navigate to detail
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProjectDetailScreen(project: project),
                          ),
                        );
                      },
                      onLongPress: () {
                        // Delete confirmation
                        showDialog(
                            context: context,
                            builder: (cntx) => AlertDialog(
                                  title: const Text('Delete Project'),
                                  content: Text(
                                      'Are you sure you want to delete "${project.title}"?'),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.pop(cntx),
                                        child: const Text('Cancel')),
                                    TextButton(
                                        onPressed: () {
                                          ref
                                              .read(
                                                  projectListProvider.notifier)
                                              .deleteProject(project.id);
                                          Navigator.pop(cntx);
                                        },
                                        child: const Text('Delete',
                                            style:
                                                TextStyle(color: Colors.red))),
                                  ],
                                ));
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '#P00${project.id.toString().substring(project.id.toString().length - 1)}', // Fake short ID
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: project.progress >= 1.0
                                        ? Colors.green[100]
                                        : Colors.blue[100],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    project.progress >= 1.0
                                        ? 'Completed'
                                        : 'In Progress',
                                    style: TextStyle(
                                      color: project.progress >= 1.0
                                          ? Colors.green[800]
                                          : Colors.blue[800],
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              project.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              project.description,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Started: ${DateFormat('MMM d, yyyy').format(project.createdAt)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                                Text(
                                  '${(project.progress * 100).toInt()}%',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: project.progress,
                              backgroundColor: Colors.grey[200],
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
