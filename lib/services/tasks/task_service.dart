import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/tasks/domain/task_model.dart';

final taskServiceProvider = Provider<TaskService>((ref) {
  return TaskService();
});

class TaskService {
  static const String _boxName = 'tasksBox';

  Future<Box<TaskModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<TaskModel>(_boxName);
    } else {
      return await Hive.openBox<TaskModel>(_boxName);
    }
  }

  Future<List<TaskModel>> getTasksByProject(int projectId) async {
    final box = await _box;
    return box.values.where((task) => task.projectId == projectId).toList();
  }

  Future<List<TaskModel>> getTasksForEngineer(int engineerId) async {
    final box = await _box;
    return box.values.where((task) => task.assigneeId == engineerId).toList();
  }

  Future<List<TaskModel>> getTasksForWorker(String workerId) async {
    final box = await _box;
    return box.values
        .where((task) => task.assignedWorkerIds.contains(workerId))
        .toList();
  }

  Future<void> addTask(TaskModel task) async {
    final box = await _box;
    await box.add(task);
  }

  Future<void> updateTaskStatus(int taskId, String status) async {
    final box = await _box;
    final Map<dynamic, TaskModel> map = box.toMap();
    dynamic keyHelper;
    map.forEach((key, value) {
      if (value.id == taskId) {
        keyHelper = key;
      }
    });

    if (keyHelper != null) {
      final task = box.get(keyHelper);
      if (task != null) {
        await box.put(keyHelper,
            task.copyWith(status: status, updatedAt: DateTime.now()));
      }
    }
  }
}
