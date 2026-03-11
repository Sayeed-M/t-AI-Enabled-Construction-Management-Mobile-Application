import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../auth/domain/user_model.dart';
import '../domain/project_model.dart';

class AssignTeamScreen extends StatefulWidget {
  final ProjectModel project;

  const AssignTeamScreen({super.key, required this.project});

  @override
  State<AssignTeamScreen> createState() => _AssignTeamScreenState();
}

class _AssignTeamScreenState extends State<AssignTeamScreen> {
  final Set<int> _selectedIds = {};

  Future<void> _saveAssignments() async {
    final box = Hive.box<ProjectModel>('projectsBox');
    // Find key if not using auto-id by index, but we have ID.
    // Assuming adding logic was simple `.add`, we need to find key to update.
    final key = box.keys.firstWhere((k) => box.get(k)?.id == widget.project.id);

    final updatedProject = widget.project.copyWith(
      assignedEngineerIds: _selectedIds.toList(),
      status: 'active', // Activate now
    );

    await box.put(key, updatedProject);

    // Notify Engineers (Mock)
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                'Assigned ${_selectedIds.length} engineers. Project is Active!')),
      );
      Navigator.popUntil(context, ModalRoute.withName('/adminDashboard'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Team')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Select Engineers for "${widget.project.title}"',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<UserModel>('usersBox').listenable(),
              builder: (context, Box<UserModel> box, _) {
                final engineers = box.values
                    .where((u) => u.role.toLowerCase() == 'engineer')
                    .toList();

                if (engineers.isEmpty) {
                  return const Center(
                      child: Text(
                          'No Engineers Found. Add them in User Management.'));
                }

                return ListView.builder(
                  itemCount: engineers.length,
                  itemBuilder: (context, index) {
                    final engineer = engineers[index];
                    final isSelected = _selectedIds.contains(engineer.id);
                    // Mock availability/cost
                    return CheckboxListTile(
                      value: isSelected,
                      title: Text(engineer.name),
                      subtitle: Text(
                          'ID: ${engineer.id} • Civil Engineer'), // Mock specialization
                      secondary: CircleAvatar(child: Text(engineer.name[0])),
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedIds.add(engineer.id);
                          } else {
                            _selectedIds.remove(engineer.id);
                          }
                        });
                      },
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: CustomButton(
              text: 'Confirm Assignment',
              onPressed: _saveAssignments,
            ),
          ),
        ],
      ),
    );
  }
}
