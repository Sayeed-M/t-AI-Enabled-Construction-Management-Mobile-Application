import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/project_model.dart';
import 'project_controller.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/custom_button.dart';

class ProjectDetailScreen extends ConsumerStatefulWidget {
  final ProjectModel project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  ConsumerState<ProjectDetailScreen> createState() =>
      _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends ConsumerState<ProjectDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late double _progress;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.project.title);
    _descController = TextEditingController(text: widget.project.description);
    _progress = widget.project.progress;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      // Reset if cancelling
      if (!_isEditing) {
        _titleController.text = widget.project.title;
        _descController.text = widget.project.description;
        _progress = widget.project.progress;
      }
    });
  }

  void _saveChanges() {
    final updatedProject = ProjectModel(
      id: widget.project.id,
      title: _titleController.text,
      description: _descController.text,
      progress: _progress,
      taskIds: widget.project.taskIds,
      createdAt: widget.project.createdAt,
      updatedAt: DateTime.now(),
      budget: widget.project.budget,
      budgetUsed: widget.project.budgetUsed,
    );

    ref.read(projectListProvider.notifier).updateProject(updatedProject);

    // In a real app, logic to handle navigation stack updates or optimistic UI update would specific,
    // but here we just pop or stay.
    setState(() {
      _isEditing = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Project updated successfully')),
    );

    // Ideally we navigate back or update the widget.project locally if we stay.
    // Since this is a StatefulWidget taking project as param, it might show stale data unless we pop.
    // For simplicity, we assume we might pop or the user will reload.
    // But to show updates immediately, we'd need to listen to the provider.
    // Since we're just editing, let's pop to list to see changes.
    Navigator.pop(context);
  }

  void _deleteProject() {
    showDialog(
        context: context,
        builder: (cntx) => AlertDialog(
              title: const Text('Delete Project'),
              content: const Text('Are you sure? This cannot be undone.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(cntx),
                    child: const Text('Cancel')),
                TextButton(
                    onPressed: () {
                      ref
                          .read(projectListProvider.notifier)
                          .deleteProject(widget.project.id);
                      Navigator.pop(cntx); // Close dialog
                      Navigator.pop(context); // Close screen
                    },
                    child: const Text('Delete',
                        style: TextStyle(color: Colors.red))),
              ],
            ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Project' : widget.project.title),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: _toggleEdit,
          ),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteProject,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Project Info Section
            Text(
              'Project Info',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (_isEditing) ...[
              CustomTextField(
                  label: 'Project Name', controller: _titleController),
              const SizedBox(height: 16),
              CustomTextField(
                  label: 'Description', controller: _descController),
              const SizedBox(height: 24),
              Text('Progress: ${(_progress * 100).toInt()}%',
                  style: theme.textTheme.titleMedium),
              Slider(
                value: _progress,
                min: 0.0,
                max: 1.0,
                divisions: 100,
                label: '${(_progress * 100).toInt()}%',
                activeColor: theme.colorScheme.primary,
                onChanged: (val) {
                  setState(() {
                    _progress = val;
                  });
                },
              ),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Save Changes',
                onPressed: _saveChanges,
              ),
            ] else ...[
              // View Mode
              Card(
                elevation: 0,
                color: Colors.grey[100],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Description',
                          style: theme.textTheme.labelLarge
                              ?.copyWith(color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(widget.project.description,
                          style: theme.textTheme.bodyLarge),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Progress',
                              style: theme.textTheme.labelLarge
                                  ?.copyWith(color: Colors.grey)),
                          Text('${(widget.project.progress * 100).toInt()}%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: widget.project.progress,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                        color: theme.colorScheme.primary,
                        backgroundColor: Colors.grey[300],
                      ),
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 32),

            // Tasks Section (Placeholder for now as per requirements we just list taskIds or button)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tasks Overview',
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(onPressed: () {}, child: const Text('View All')),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.project.taskIds.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.assignment_outlined,
                        size: 48, color: Colors.grey),
                    const SizedBox(height: 8),
                    const Text('No tasks assigned yet'),
                    const SizedBox(height: 8),
                    ElevatedButton(
                        onPressed: () {}, child: const Text('Add First Task')),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: widget.project.taskIds.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text('Task ID: ${widget.project.taskIds[index]}'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
