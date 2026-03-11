import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/project_model.dart';
import '../data/project_repository.dart';

final projectRepositoryProvider = Provider((ref) => ProjectRepository());

final projectListProvider = StateNotifierProvider<ProjectListController,
    AsyncValue<List<ProjectModel>>>((ref) {
  return ProjectListController(ref.watch(projectRepositoryProvider));
});

class ProjectListController
    extends StateNotifier<AsyncValue<List<ProjectModel>>> {
  final ProjectRepository _repository;

  ProjectListController(this._repository) : super(const AsyncValue.loading()) {
    loadProjects();
  }

  Future<void> loadProjects() async {
    try {
      final projects = await _repository.getAllProjects();
      state = AsyncValue.data(projects);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addProject(String title, String description) async {
    final newId = DateTime.now().millisecondsSinceEpoch; // Simple ID generation
    final project = ProjectModel(
      id: newId,
      title: title,
      description: description,
      progress: 0.0,
      taskIds: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      budget: 0.0,
    );

    try {
      await _repository.addProject(project);
      await loadProjects(); // Reload to reflect changes
    } catch (e) {
      // Handle error
    }
  }

  Future<void> updateProject(ProjectModel project) async {
    try {
      await _repository.updateProject(project);
      await loadProjects();
    } catch (e) {
      // Handle error
    }
  }

  Future<void> deleteProject(int id) async {
    try {
      await _repository.deleteProject(id);
      await loadProjects();
    } catch (e) {
      // Handle error
    }
  }
}
