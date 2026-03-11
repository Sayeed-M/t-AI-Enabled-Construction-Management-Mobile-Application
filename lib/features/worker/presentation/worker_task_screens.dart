import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../tasks/domain/task_model.dart';
import '../../auth/domain/user_model.dart';
import 'widgets/worker_widgets.dart';

// --- List Screen ---
class WorkerTaskListScreen extends StatefulWidget {
  const WorkerTaskListScreen({super.key});

  @override
  State<WorkerTaskListScreen> createState() => _WorkerTaskListScreenState();
}

class _WorkerTaskListScreenState extends State<WorkerTaskListScreen> {
  String _filter = 'All'; // All, Pending, InProgress, Done

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Tasks')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['All', 'Pending', 'InProgress', 'Done'].map((status) {
                final isSelected = _filter == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(status),
                    selected: isSelected,
                    onSelected: (_) => setState(() => _filter = status),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<TaskModel>('tasksBox').listenable(),
              builder: (context, Box<TaskModel> box, _) {
                final userBox = Hive.box<UserModel>('usersBox');
                final workerId = userBox.values
                    .firstWhere((u) => u.role.toLowerCase() == 'worker')
                    .id;

                final tasks = box.values
                    .where(
                        (t) => t.assigneeId == workerId || t.assigneeId == null)
                    .where((t) {
                  if (_filter == 'All') return true;
                  if (_filter == 'Pending') {
                    return t.status.toLowerCase() == 'todo';
                  }
                  if (_filter == 'InProgress') {
                    return t.status.toLowerCase() == 'inprogress';
                  }
                  if (_filter == 'Done') {
                    return t.status.toLowerCase() == 'done';
                  }
                  return true;
                }).toList();

                if (tasks.isEmpty) {
                  return const Center(child: Text('No tasks found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      task: task,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WorkerTaskDetailScreen(task: task),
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

// --- Detail Screen ---
class WorkerTaskDetailScreen extends StatefulWidget {
  final TaskModel task;
  const WorkerTaskDetailScreen({super.key, required this.task});

  @override
  State<WorkerTaskDetailScreen> createState() => _WorkerTaskDetailScreenState();
}

class _WorkerTaskDetailScreenState extends State<WorkerTaskDetailScreen> {
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.task.status;
  }

  void _updateStatus(String newStatus) {
    setState(() => _status = newStatus);

    final box = Hive.box<TaskModel>('tasksBox');
    final updatedTask = TaskModel(
      id: widget.task.id,
      title: widget.task.title,
      description: widget.task.description,
      status: newStatus,
      projectId: widget.task.projectId,
      createdAt: widget.task.createdAt,
      updatedAt: DateTime.now(),
      assigneeId: widget.task.assigneeId,
    );
    box.put(widget.task.id, updatedTask);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Marked as $newStatus')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                StatusChip(status: _status),
                Text('ID: #${widget.task.id}',
                    style: const TextStyle(color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 16),
            Text(widget.task.title,
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(widget.task.description,
                style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 24),
            const Text('Actions:',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                if (_status != 'inProgress')
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _updateStatus('inProgress'),
                      child: const Text('Start Work'),
                    ),
                  ),
                const SizedBox(width: 16),
                if (_status != 'done')
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _updateStatus('done'),
                      child: const Text('Mark Complete'),
                    ),
                  ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
