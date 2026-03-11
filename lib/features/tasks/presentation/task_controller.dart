import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/task_model.dart';
import '../data/task_repository.dart';

final taskRepositoryProvider = Provider((ref) => TaskRepository());

final taskListProvider =
    StateNotifierProvider<TaskListController, AsyncValue<List<TaskModel>>>(
        (ref) {
  return TaskListController(ref.watch(taskRepositoryProvider));
});

class TaskListController extends StateNotifier<AsyncValue<List<TaskModel>>> {
  final TaskRepository _repository;

  TaskListController(this._repository) : super(const AsyncValue.loading()) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    try {
      final tasks = await _repository.getAllTasks();
      // Sort: Newest first
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      state = AsyncValue.data(tasks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTask({
    required String title,
    required String description,
    required String status,
    required int projectId,
    DateTime? deadline,
    List<String> materials = const [],
    List<String> tools = const [],
    List<String> assignedWorkerIds = const [],
  }) async {
    try {
      final newId = DateTime.now().millisecondsSinceEpoch;
      final task = TaskModel(
        id: newId,
        title: title,
        description: description,
        status: status,
        projectId: projectId,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        deadline: deadline,
        materialsRequired: materials,
        toolsRequired: tools,
        assignedWorkerIds: assignedWorkerIds,
      );

      await _repository.addTask(task);
      await loadTasks();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateTaskStatus(TaskModel task, String newStatus) async {
    try {
      // Manually copy with new status since we didn't edit the model file
      final updatedTask = TaskModel(
        id: task.id,
        title: task.title,
        description: task.description,
        status: newStatus,
        projectId: task.projectId,
        createdAt: task.createdAt,
        updatedAt: DateTime.now(),
      );

      await _repository.updateTask(updatedTask);
      await loadTasks();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateTaskDetails(
      TaskModel task, String title, String description, String status) async {
    try {
      final updatedTask = TaskModel(
        id: task.id,
        title: title,
        description: description,
        status: status,
        projectId: task.projectId,
        createdAt: task.createdAt,
        updatedAt: DateTime.now(),
      );

      await _repository.updateTask(updatedTask);
      await loadTasks();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _repository.deleteTask(id);
      await loadTasks();
    } catch (e) {
      // Handle error
    }
  }
}
