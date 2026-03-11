import 'package:hive_flutter/hive_flutter.dart';
import '../domain/task_model.dart';

class TaskRepository {
  static const String _boxName = 'tasksBox';

  Future<Box<TaskModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<TaskModel>(_boxName);
    } else {
      return await Hive.openBox<TaskModel>(_boxName);
    }
  }

  // CREATE
  Future<void> addTask(TaskModel task) async {
    final box = await _box;
    await box.put(task.id, task);
  }

  // READ
  Future<List<TaskModel>> getAllTasks() async {
    // Fallback if adapter not ready
    if (!Hive.isAdapterRegistered(2)) {
      return [];
    }
    final box = await _box;
    return box.values.toList();
  }

  // UPDATE
  Future<void> updateTask(TaskModel task) async {
    final box = await _box;
    await box.put(task.id, task);
  }

  // DELETE
  Future<void> deleteTask(int id) async {
    final box = await _box;
    await box.delete(id);
  }
}
