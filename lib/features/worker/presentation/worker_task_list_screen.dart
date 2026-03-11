import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../tasks/domain/task_model.dart';

class WorkerTaskListScreen extends StatefulWidget {
  const WorkerTaskListScreen({super.key});

  @override
  State<WorkerTaskListScreen> createState() => _WorkerTaskListScreenState();
}

class _WorkerTaskListScreenState extends State<WorkerTaskListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
          ],
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<TaskModel>('tasksBox').listenable(),
        builder: (context, Box<TaskModel> box, _) {
          final allTasks = box.values.toList();
          final activeTasks = allTasks
              .where((t) => t.status != 'done' && t.status != 'Verified')
              .toList();
          final completedTasks = allTasks
              .where((t) => t.status == 'done' || t.status == 'Verified')
              .toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildTaskList(activeTasks, isActive: true),
              _buildTaskList(completedTasks, isActive: false),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTaskList(List<TaskModel> tasks, {required bool isActive}) {
    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(isActive ? Icons.assignment : Icons.assignment_turned_in,
                size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              isActive ? 'No active tasks' : 'No completed history',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            onTap: () {
              Navigator.pushNamed(context, '/workerTaskDetail',
                  arguments: task);
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      _buildStatusChip(task.status),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(task.description,
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.person,
                              size: 16, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            'Assigned By: Engineer',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.calendar_today,
                              size: 16, color: Colors.redAccent),
                          const SizedBox(width: 4),
                          Text(
                            task.deadline != null
                                ? DateFormat('MMM d').format(task.deadline!)
                                : 'No Deadline',
                            style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'todo':
      case 'pending':
        color = Colors.orange;
        break;
      case 'in_progress':
      case 'inprogress':
        color = Colors.blue;
        break;
      case 'done':
      case 'completed':
        color = Colors.green;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        status.toUpperCase(),
        style:
            TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
