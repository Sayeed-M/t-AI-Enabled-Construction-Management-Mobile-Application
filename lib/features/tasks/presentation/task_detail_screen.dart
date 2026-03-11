import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../domain/task_model.dart';
import 'task_controller.dart';
import '../../../../core/widgets/custom_textfield.dart';
import '../../../../core/widgets/custom_button.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final TaskModel task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  late String _status;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _descController = TextEditingController(text: widget.task.description);
    _status = widget.task.status;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _saveChanges() async {
    await ref.read(taskListProvider.notifier).updateTaskDetails(
          widget.task,
          _titleController.text,
          _descController.text,
          _status,
        );

    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Task updated')));
      Navigator.pop(context);
    }
  }

  void _deleteTask() async {
    await ref.read(taskListProvider.notifier).deleteTask(widget.task.id);
    if (mounted) {
      Navigator.pop(context); // Close dialog
      Navigator.pop(context); // Close screen
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Status Dropdown Items
    const statusItems = [
      DropdownMenuItem(value: 'todo', child: Text('To Do')),
      DropdownMenuItem(value: 'inProgress', child: Text('In Progress')),
      DropdownMenuItem(value: 'done', child: Text('Done')),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Task' : widget.task.title),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () {
              setState(() {
                _isEditing = !_isEditing;
                if (!_isEditing) {
                  // Reset
                  _titleController.text = widget.task.title;
                  _descController.text = widget.task.description;
                  _status = widget.task.status;
                }
              });
            },
          ),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Task'),
                    content: const Text('Are you sure?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Cancel')),
                      TextButton(
                          onPressed: _deleteTask,
                          child: const Text('Delete',
                              style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isEditing) ...[
              CustomTextField(label: 'Title', controller: _titleController),
              const SizedBox(height: 16),
              CustomTextField(
                  label: 'Description',
                  controller: _descController,
                  maxLines: 4),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey(_status), // Ensure rebuild on external change
                initialValue: _status,
                items: statusItems,
                onChanged: (val) => setState(() => _status = val!),
                decoration: InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                ),
              ),
              const SizedBox(height: 32),
              CustomButton(text: 'Save Changes', onPressed: _saveChanges),
            ] else ...[
              // View Mode
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Status', style: theme.textTheme.labelSmall),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getStatusColor(widget.task.status)
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getStatusText(widget.task.status),
                        style: TextStyle(
                          color: _getStatusColor(widget.task.status),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text('Description', style: theme.textTheme.labelSmall),
                    const SizedBox(height: 4),
                    Text(widget.task.description,
                        style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Created: ${DateFormat('MMM d, yyyy h:mm a').format(widget.task.createdAt)}',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'inProgress':
        return Colors.orange;
      case 'done':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'inProgress':
        return 'In Progress';
      case 'done':
        return 'Done';
      default:
        return 'To Do';
    }
  }
}
