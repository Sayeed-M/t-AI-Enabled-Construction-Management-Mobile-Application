import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/project_model.dart';
import '../../auth/domain/user_model.dart';
import 'widgets/project_card.dart';

class EngineerProjectsScreen extends ConsumerStatefulWidget {
  const EngineerProjectsScreen({super.key});

  @override
  ConsumerState<EngineerProjectsScreen> createState() =>
      _EngineerProjectsScreenState();
}

class _EngineerProjectsScreenState
    extends ConsumerState<EngineerProjectsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    // Get Current Engineer
    final userBox = Hive.box<UserModel>('usersBox');
    final currentUser = userBox.isNotEmpty
        ? userBox.values.firstWhere((u) => u.role == 'Engineer',
            orElse: () => userBox.values.first)
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/engineerDailyReport'),
        label: const Text('Daily Report'),
        icon: const Icon(Icons.add_task),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search projects...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable:
                  Hive.box<ProjectModel>('projectsBox').listenable(),
              builder: (context, Box<ProjectModel> box, _) {
                var projects = box.values.toList();

                // Filter projects assigned to this engineer
                if (currentUser != null) {
                  projects = projects
                      .where(
                          (p) => p.assignedEngineerIds.contains(currentUser.id))
                      .toList();
                }

                if (_searchQuery.isNotEmpty) {
                  projects = projects
                      .where((p) =>
                          p.name
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase()) ||
                          p.location
                              .toLowerCase()
                              .contains(_searchQuery.toLowerCase()))
                      .toList();
                }

                if (projects.isEmpty) {
                  return const Center(
                      child: Text(
                          'No projects assigned. Contact Admin to get started.'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    return ProjectCard(
                      project: project,
                      taskCount: 5, // Placeholder
                      issueCount: 2, // Placeholder
                      onAccept: () async {
                        // Accept Logic
                        final updatedProject =
                            project.copyWith(status: 'active');
                        await box.put(project.id, updatedProject);
                        if (mounted) {
                          ScaffoldMessenger.of(this.context).showSnackBar(
                            const SnackBar(
                                content: Text('Project Accepted Successfully!'),
                                backgroundColor: Colors.green),
                          );
                        }
                      },
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/engineerProjectDetail',
                          arguments: project,
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
