import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../worker/domain/worker_model.dart';
import '../domain/team_model.dart';

class TeamManagementScreen extends StatefulWidget {
  const TeamManagementScreen({super.key});

  @override
  State<TeamManagementScreen> createState() => _TeamManagementScreenState();
}

class _TeamManagementScreenState extends State<TeamManagementScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Management'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddTeamDialog,
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<TeamModel>('teamsBox').listenable(),
        builder: (context, Box<TeamModel> teamsBox, _) {
          return ValueListenableBuilder(
            valueListenable: Hive.box<WorkerModel>('workersBox').listenable(),
            builder: (context, Box<WorkerModel> workersBox, _) {
              final teams = teamsBox.values.toList();

              if (teams.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.group_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No teams created yet'),
                      SizedBox(height: 8),
                      Text(
                        'Tap the + button to create a new team',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: teams.length,
                itemBuilder: (context, index) {
                  final team = teams[index];
                  final workers = workersBox.values.where((w) {
                    final workerId = int.tryParse(w.id) ?? -1;
                    return team.memberIds.contains(workerId);
                  }).toList();

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ExpansionTile(
                      title: Text(
                        team.teamName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text('Engineer ID: ${team.engineerId}'),
                          Text('Project ID: ${team.projectId}'),
                          Text('Members: ${team.memberIds.length}'),
                        ],
                      ),
                      children: [
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Current Goal:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              Text(team.currentGoal),
                              const SizedBox(height: 16),
                              const Text(
                                'Team Members:',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 8),
                              if (workers.isEmpty)
                                const Text(
                                  'No workers assigned to this team',
                                  style: TextStyle(color: Colors.grey),
                                )
                              else
                                ...workers.map((worker) => ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: Colors.blue.shade100,
                                        child: Text(
                                          worker.name[0].toUpperCase(),
                                          style: const TextStyle(
                                              color: Colors.blue),
                                        ),
                                      ),
                                      title: Text(worker.name),
                                      subtitle: Text(worker.skillType),
                                    )),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () =>
                                          _showEditTeamDialog(team),
                                      icon: const Icon(Icons.edit),
                                      label: const Text('Edit Team'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _deleteTeam(team),
                                      icon: const Icon(Icons.delete),
                                      label: const Text('Delete'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  void _showAddTeamDialog() {
    final teamNameController = TextEditingController();
    final engineerIdController = TextEditingController();
    final projectIdController = TextEditingController();
    final goalController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create New Team'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: teamNameController,
                decoration: const InputDecoration(
                  labelText: 'Team Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: engineerIdController,
                decoration: const InputDecoration(
                  labelText: 'Engineer ID',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: projectIdController,
                decoration: const InputDecoration(
                  labelText: 'Project ID',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: goalController,
                decoration: const InputDecoration(
                  labelText: 'Current Goal',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final teamId = DateTime.now().millisecondsSinceEpoch.toString();
              final team = TeamModel(
                id: teamId,
                teamName: teamNameController.text,
                projectId: int.tryParse(projectIdController.text) ?? 0,
                engineerId: int.tryParse(engineerIdController.text) ?? 0,
                memberIds: [],
                currentGoal: goalController.text,
                createdAt: DateTime.now(),
              );

              Hive.box<TeamModel>('teamsBox').put(teamId, team);
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Team created successfully')),
              );
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditTeamDialog(TeamModel team) {
    final teamNameController = TextEditingController(text: team.teamName);
    final goalController = TextEditingController(text: team.currentGoal);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Team'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: teamNameController,
              decoration: const InputDecoration(
                labelText: 'Team Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: goalController,
              decoration: const InputDecoration(
                labelText: 'Current Goal',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final updatedTeam = TeamModel(
                id: team.id,
                teamName: teamNameController.text,
                projectId: team.projectId,
                engineerId: team.engineerId,
                memberIds: team.memberIds,
                currentGoal: goalController.text,
                createdAt: team.createdAt,
              );

              Hive.box<TeamModel>('teamsBox').put(team.id, updatedTeam);
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Team updated successfully')),
              );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteTeam(TeamModel team) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Team'),
        content: Text('Are you sure you want to delete "${team.teamName}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Hive.box<TeamModel>('teamsBox').delete(team.id);
              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Team deleted')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
