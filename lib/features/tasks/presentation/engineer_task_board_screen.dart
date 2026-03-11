import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../auth/domain/user_model.dart';
import '../domain/task_model.dart';
import '../../tasks/presentation/widgets/task_card.dart';

class EngineerTaskBoardScreen extends ConsumerStatefulWidget {
  const EngineerTaskBoardScreen({super.key});

  @override
  ConsumerState<EngineerTaskBoardScreen> createState() =>
      _EngineerTaskBoardScreenState();
}

class _EngineerTaskBoardScreenState
    extends ConsumerState<EngineerTaskBoardScreen> {
  // Simulating engineer ID fetch (replace with Auth Provider logic in real app)
  int get _currentUserId {
    final userBox = Hive.box<UserModel>('usersBox');
    final engineer = userBox.values.firstWhere((u) => u.role == 'Engineer',
        orElse: () => userBox.values.first);
    return engineer.id;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks'),
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<TaskModel>('tasksBox').listenable(),
        builder: (context, Box<TaskModel> box, _) {
          // Filter tasks assigned to current engineer
          final tasks =
              box.values.where((t) => t.assigneeId == _currentUserId).toList();

          final todoTasks = tasks.where((t) => t.status == 'To Do').toList();
          final inProgressTasks =
              tasks.where((t) => t.status == 'In Progress').toList();
          final doneTasks = tasks.where((t) => t.status == 'Done').toList();

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildColumn('To Do', todoTasks, Colors.grey),
                _buildColumn('In Progress', inProgressTasks, Colors.blue),
                _buildColumn('Done', doneTasks, Colors.green),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildColumn(String title, List<TaskModel> tasks, Color color) {
    return Container(
      width: 300,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tasks.length.toString(),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                  child:
                      Text('No tasks', style: TextStyle(color: Colors.grey))),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TaskCard(
                    task: tasks[index],
                    onTap: () {
                      // Navigate to detail (maybe shared with admin or read-only)
                    },
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
