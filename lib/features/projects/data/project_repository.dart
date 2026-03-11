import 'package:flutter/foundation.dart'; // For ValueListenable
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/project_model.dart';

class ProjectRepository {
  static const String _boxName = 'projectsBox';

  Future<Box<ProjectModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<ProjectModel>(_boxName);
    } else {
      return await Hive.openBox<ProjectModel>(_boxName);
    }
  }

  // CREATE
  Future<void> addProject(ProjectModel project) async {
    final box = await _box;
    await box.put(project.id, project);
  }

  // READ
  Future<List<ProjectModel>> getAllProjects() async {
    // TEMPORARY FALLBACK until build_runner is run and adapter registered
    // We return dummy data if box is not opened properly or empty
    // REMOVE THIS IN PRODUCTION
    if (!Hive.isAdapterRegistered(1)) {
      return [
        ProjectModel(
          id: 1,
          title: 'Downtown Plaza',
          description: 'Commercial complex construction in Mumbai.',
          progress: 0.75,
          taskIds: [1, 2],
          createdAt: DateTime(2024, 1, 15),
          updatedAt: DateTime.now(),
          startDate: DateTime(2024, 1, 15),
          endDate: DateTime(2024, 6, 30),
          budget: 50000000.0,
          budgetUsed: 12000000.0,
          location: 'Mumbai',
        ),
        ProjectModel(
          id: 2,
          title: 'Tech Hub',
          description: 'IT Park development in Bangalore.',
          progress: 0.30,
          taskIds: [],
          createdAt: DateTime(2024, 2, 1),
          updatedAt: DateTime.now(),
          startDate: DateTime(2024, 2, 1),
          endDate: DateTime(2024, 11, 15),
          budget: 85000000.0,
          budgetUsed: 25000000.0,
          location: 'Bangalore',
        ),
      ];
    }

    final box = await _box;
    return box.values.toList();
  }

  Future<ProjectModel?> getProjectById(int id) async {
    final box = await _box;
    return box.get(id);
  }

  // UPDATE
  Future<void> updateProject(ProjectModel project) async {
    final box = await _box;
    await box.put(project.id, project);
  }

  // DELETE
  Future<void> deleteProject(int id) async {
    final box = await _box;
    await box.delete(id);
  }

  // Listen to changes
  ValueListenable<Box<ProjectModel>> getListenable() {
    // If box isn't open, this might fail, so usually we ensure box is open in init.
    // For safety in this demo architecture:
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<ProjectModel>(_boxName).listenable();
    } else {
      // Just throw or return something valid once box is opened.
      // In a real app we'd await initialization.
      throw Exception('Box not open');
    }
  }
}
