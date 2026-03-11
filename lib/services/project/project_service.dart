import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/projects/domain/project_model.dart';
import '../../features/projects/domain/engineer_assignment_model.dart'; // Ensure exported or path is correct

final projectServiceProvider = Provider<ProjectService>((ref) {
  return ProjectService();
});

class ProjectService {
  static const String _projectBoxName = 'projectsBox';
  static const String _assignmentBoxName = 'engineerAssignmentsBox';

  Future<Box<ProjectModel>> get _projectBox async {
    if (Hive.isBoxOpen(_projectBoxName)) {
      return Hive.box<ProjectModel>(_projectBoxName);
    } else {
      return await Hive.openBox<ProjectModel>(_projectBoxName);
    }
  }

  Future<Box<EngineerAssignmentModel>> get _assignmentBox async {
    if (Hive.isBoxOpen(_assignmentBoxName)) {
      return Hive.box<EngineerAssignmentModel>(_assignmentBoxName);
    } else {
      return await Hive.openBox<EngineerAssignmentModel>(_assignmentBoxName);
    }
  }

  Future<List<ProjectModel>> getAllProjects() async {
    final box = await _projectBox;
    return box.values.toList();
  }

  Future<void> addProject(ProjectModel project) async {
    final box = await _projectBox;
    await box.add(project); // Or put with ID if manually managed
  }

  Future<void> updateProject(ProjectModel project) async {
    // Requires key awareness. If using int id, we might use put(id, project)
    // Assuming Hive key is separate or we search by ID.
    // For now, simpler implementation:
    final box = await _projectBox;
    final Map<dynamic, ProjectModel> map = box.toMap();
    dynamic keyHelper;
    map.forEach((key, value) {
      if (value.id == project.id) {
        keyHelper = key;
      }
    });
    if (keyHelper != null) {
      await box.put(keyHelper, project);
    }
  }

  Future<void> assignEngineerToProject(
      int engineerId, int projectId, String role) async {
    final box = await _assignmentBox;
    final assignment = EngineerAssignmentModel(
      engineerId: engineerId,
      projectId: projectId,
      role: role,
    );
    await box.add(assignment);

    // Also update ProjectModel's assigned list
    final projectBox = await _projectBox;
    final projects = projectBox.values.where((p) => p.id == projectId);
    if (projects.isNotEmpty) {
      final project = projects.first;
      final updatedList = List<int>.from(project.assignedEngineerIds)
        ..add(engineerId);
      final updatedProject = project.copyWith(assignedEngineerIds: updatedList);
      await updateProject(updatedProject);
    }
  }

  Future<List<EngineerAssignmentModel>> getAssignmentsForProject(
      int projectId) async {
    final box = await _assignmentBox;
    return box.values.where((a) => a.projectId == projectId).toList();
  }
}
