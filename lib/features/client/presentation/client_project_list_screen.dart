import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../projects/domain/project_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'widgets/client_project_card.dart';

class ClientProjectListScreen extends ConsumerStatefulWidget {
  const ClientProjectListScreen({super.key});

  @override
  ConsumerState<ClientProjectListScreen> createState() =>
      _ClientProjectListScreenState();
}

class _ClientProjectListScreenState
    extends ConsumerState<ClientProjectListScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search projects...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable:
                  Hive.box<ProjectModel>('projectsBox').listenable(),
              builder: (context, Box<ProjectModel> box, _) {
                // Get Current Client
                final clientUser = ref.watch(authProvider).value;

                if (clientUser == null) {
                  return const Center(child: Text("Please login"));
                }

                final projects = box.values
                    .where((p) =>
                        p.clientId == clientUser.id ||
                        p.clientId == null) // Show all or match
                    .where((p) => p.title
                        .toLowerCase()
                        .contains(_searchQuery.toLowerCase()))
                    .toList();

                if (projects.isEmpty) {
                  return const Center(child: Text('No projects found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: projects.length,
                  itemBuilder: (context, index) {
                    final project = projects[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClientProjectCard(
                        project: project,
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/clientProjectDetail',
                          arguments: project,
                        ),
                      ),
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
