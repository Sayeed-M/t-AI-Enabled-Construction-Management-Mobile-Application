import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../features/auth/domain/user_model.dart';
import '../../../../features/tasks/domain/task_model.dart';
import '../../../../features/tasks/presentation/task_controller.dart';
import 'widgets/section_header.dart';
import 'widgets/task_card.dart';
import 'widgets/empty_state_widget.dart';
import 'task_detail_screen.dart';
import '../../../../core/widgets/custom_textfield.dart';

class TaskBoardScreen extends ConsumerWidget {
  const TaskBoardScreen({super.key});

  void _showAddTaskDialog(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final materialsCtrl = TextEditingController();
    final toolsCtrl = TextEditingController();
    DateTime? selectedDeadline;
    List<String> selectedWorkerIds = [];

    // Fetch Workers
    final userBox = Hive.box<UserModel>('usersBox');
    final workers = userBox.values.where((u) => u.role == 'Worker').toList();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('New Task Assignment'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextField(label: 'Task Title', controller: titleCtrl),
                  const SizedBox(height: 12),
                  CustomTextField(
                      label: 'Description', controller: descCtrl, maxLines: 2),
                  const SizedBox(height: 12),
                  // Deadline
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDeadline = picked);
                      }
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Deadline',
                        border: OutlineInputBorder(),
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        selectedDeadline != null
                            ? '${selectedDeadline!.day}/${selectedDeadline!.month}/${selectedDeadline!.year}'
                            : 'Select Date',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Workers Multi-Select
                  const Text('Assign Workers:',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    height: 100,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: workers.isEmpty
                        ? const Center(child: Text('No workers found'))
                        : ListView.builder(
                            itemCount: workers.length,
                            itemBuilder: (context, index) {
                              final worker = workers[index];
                              final isSelected = selectedWorkerIds
                                  .contains(worker.id.toString());
                              return CheckboxListTile(
                                title: Text(worker.name),
                                subtitle: Text(
                                    'ID: ${worker.id}'), // Show ID for verify
                                value: isSelected,
                                dense: true,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                                onChanged: (val) {
                                  setDialogState(() {
                                    if (val == true) {
                                      selectedWorkerIds
                                          .add(worker.id.toString());
                                    } else {
                                      selectedWorkerIds
                                          .remove(worker.id.toString());
                                    }
                                  });
                                },
                              );
                            },
                          ),
                  ),
                  const SizedBox(height: 12),
                  CustomTextField(
                      label: 'Materials (comma separated)',
                      controller: materialsCtrl),
                  const SizedBox(height: 12),
                  CustomTextField(
                      label: 'Tools (comma separated)', controller: toolsCtrl),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  if (titleCtrl.text.isNotEmpty) {
                    final materials = materialsCtrl.text.isNotEmpty
                        ? materialsCtrl.text
                            .split(',')
                            .map((e) => e.trim())
                            .toList()
                        : <String>[];
                    final tools = toolsCtrl.text.isNotEmpty
                        ? toolsCtrl.text
                            .split(',')
                            .map((e) => e.trim())
                            .toList()
                        : <String>[];

                    ref.read(taskListProvider.notifier).addTask(
                          title: titleCtrl.text,
                          description: descCtrl.text,
                          status: 'todo',
                          projectId: 1, // Default/Placeholder
                          deadline: selectedDeadline,
                          materials: materials,
                          tools: tools,
                          assignedWorkerIds: selectedWorkerIds,
                        );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Task Assigned to ${selectedWorkerIds.length} workers'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                },
                child: const Text('Publish Task'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(taskListProvider);

    // Filter tasks
    final todoTasks = <TaskModel>[];
    final progressTasks = <TaskModel>[];
    final doneTasks = <TaskModel>[];

    tasksAsync.whenData((tasks) {
      for (var task in tasks) {
        if (task.status == 'todo') {
          todoTasks.add(task);
        } else if (task.status == 'inProgress') {
          progressTasks.add(task);
        } else if (task.status == 'done') {
          doneTasks.add(task);
        }
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Board'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context, ref),
        child: const Icon(Icons.add),
      ),
      body: tasksAsync.when(
        data: (_) => LayoutBuilder(
          builder: (context, constraints) {
            // Check if we need scrollable row (mobile) or plain row (tablet)
            // For mobile, fixed width columns in ListView
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  _BoardColumn(
                    title: 'To Do',
                    tasks: todoTasks,
                    status: 'todo',
                    color: Colors.blue,
                    width: constraints.maxWidth * 0.85, // 85% width on mobile
                  ),
                  const SizedBox(width: 16),
                  _BoardColumn(
                    title: 'In Progress',
                    tasks: progressTasks,
                    status: 'inProgress',
                    color: Colors.orange,
                    width: constraints.maxWidth * 0.85,
                  ),
                  const SizedBox(width: 16),
                  _BoardColumn(
                    title: 'Done',
                    tasks: doneTasks,
                    status: 'done',
                    color: Colors.green,
                    width: constraints.maxWidth * 0.85,
                  ),
                ],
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

class _BoardColumn extends ConsumerWidget {
  final String title;
  final List<TaskModel> tasks;
  final String status;
  final Color color;
  final double width;

  const _BoardColumn({
    required this.title,
    required this.tasks,
    required this.status,
    required this.color,
    required this.width,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          SectionHeader(title: title, count: tasks.length, color: color),
          Expanded(
            child: DragTarget<TaskModel>(
              onWillAcceptWithDetails: (details) =>
                  details.data.status !=
                  status, // Only accept from other columns
              onAcceptWithDetails: (details) {
                // Update status
                ref
                    .read(taskListProvider.notifier)
                    .updateTaskStatus(details.data, status);
              },
              builder: (context, candidateData, rejectedData) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: candidateData.isNotEmpty
                        ? color.withValues(alpha: 0.1)
                        : null,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: tasks.isEmpty
                      ? const EmptyStateWidget(message: 'No tasks')
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 64),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return LongPressDraggable<TaskModel>(
                              data: task,
                              feedback: SizedBox(
                                width: width - 40,
                                child: Material(
                                  elevation: 6,
                                  borderRadius: BorderRadius.circular(12),
                                  child: TaskCard(task: task, onTap: () {}),
                                ),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.5,
                                child: TaskCard(task: task, onTap: () {}),
                              ),
                              child: TaskCard(
                                  task: task,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              TaskDetailScreen(task: task)),
                                    );
                                  }),
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
