import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../auth/domain/user_model.dart';
import '../../projects/domain/project_model.dart';

class AssignEngineerScreen extends StatefulWidget {
  const AssignEngineerScreen({super.key});

  @override
  State<AssignEngineerScreen> createState() => _AssignEngineerScreenState();
}

class _AssignEngineerScreenState extends State<AssignEngineerScreen> {
  ProjectModel? _selectedProject;
  final List<int> _selectedEngineers = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assign Engineers')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Project Selector
            ValueListenableBuilder(
              valueListenable:
                  Hive.box<ProjectModel>('projectsBox').listenable(),
              builder: (context, Box<ProjectModel> box, _) {
                final projects = box.values.toList();
                if (projects.isEmpty) {
                  return const Center(child: Text('No projects available'));
                }
                return DropdownButtonFormField<ProjectModel>(
                  initialValue: _selectedProject,
                  decoration: const InputDecoration(
                    labelText: 'Select Project',
                    border: OutlineInputBorder(),
                  ),
                  items: projects
                      .map((p) =>
                          DropdownMenuItem(value: p, child: Text(p.name)))
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedProject = val;
                      _selectedEngineers.clear();
                      if (val != null) {
                        _selectedEngineers.addAll(val.assignedEngineerIds);
                      }
                    });
                  },
                );
              },
            ),
            const SizedBox(height: 20),

            // Engineer List
            const Text('Select Engineers:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Expanded(
              child: _selectedProject == null
                  ? const Center(child: Text('Please select a project first'))
                  : ValueListenableBuilder(
                      valueListenable:
                          Hive.box<UserModel>('usersBox').listenable(),
                      builder: (context, Box<UserModel> box, _) {
                        final engineers = box.values
                            .where((u) => u.role.toLowerCase() == 'engineer')
                            .toList();

                        if (engineers.isEmpty) {
                          return const Center(
                              child: Text('No engineers found'));
                        }

                        return ListView.builder(
                          itemCount: engineers.length,
                          itemBuilder: (context, index) {
                            final engineer = engineers[index];
                            final isSelected =
                                _selectedEngineers.contains(engineer.id);

                            return CheckboxListTile(
                              title: Text(engineer.name),
                              subtitle:
                                  Text(engineer.phoneNumber ?? 'No Phone'),
                              value: isSelected,
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value == true) {
                                    _selectedEngineers.add(engineer.id);
                                  } else {
                                    _selectedEngineers.remove(engineer.id);
                                  }
                                });
                              },
                            );
                          },
                        );
                      },
                    ),
            ),

            // Action Buttons
            ElevatedButton(
              onPressed: _selectedProject == null ? null : _saveAssignments,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Save Assignments'),
            ),
          ],
        ),
      ),
    );
  }

  void _saveAssignments() {
    if (_selectedProject != null) {
      final box = Hive.box<ProjectModel>('projectsBox');
      final updatedProject =
          _selectedProject!.copyWith(assignedEngineerIds: _selectedEngineers);

      // Look up key by ID comparison
      // Assuming keys are consistent with ID or we iterate
      dynamic keyToUpdate;
      for (var key in box.keys) {
        final project = box.get(key);
        if (project?.id == updatedProject.id) {
          keyToUpdate = key;
          break;
        }
      }

      if (keyToUpdate != null) {
        box.put(keyToUpdate, updatedProject);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Assignments Updated')));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Project update failed')));
      }
    }
  }
}
