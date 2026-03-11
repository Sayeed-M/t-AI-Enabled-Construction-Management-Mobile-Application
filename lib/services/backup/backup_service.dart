import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
// import 'package:crypto/crypto.dart'; // Optional for checksum
import 'package:path_provider/path_provider.dart';
import '../local_storage/local_storage_service.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/projects/domain/project_model.dart';
import '../../features/tasks/domain/task_model.dart';

class BackupService {
  static const String _backupFileName = 'construction_backup.json';

  /// Exports all Hive data to a JSON file in the documents directory.
  /// Returns the absolute path of the backup file.
  Future<String> exportBackup() async {
    try {
      if (!await LocalStorageService.instance.isInitialized()) {
        await LocalStorageService.instance.init();
      }

      final Map<String, dynamic> backupData = {};

      // 1. Export Users
      final userBox = await LocalStorageService.instance.openBox('usersBox');
      backupData['users'] =
          userBox.values.map((e) => _userToJson(e as UserModel)).toList();

      // 2. Export Projects
      final projectBox =
          await LocalStorageService.instance.openBox('projectsBox');
      backupData['projects'] = projectBox.values
          .map((e) => _projectToJson(e as ProjectModel))
          .toList();

      // 3. Export Tasks
      final taskBox = await LocalStorageService.instance.openBox('tasksBox');
      backupData['tasks'] =
          taskBox.values.map((e) => _taskToJson(e as TaskModel)).toList();

      // 4. Export Other Boxes (Empty/Placeholder for now)
      backupData['attendance'] = []; // Future implementation
      backupData['issues'] = [];
      backupData['materials'] = [];
      backupData['reports'] = [];

      // Convert to JSON String
      final jsonString = jsonEncode(backupData);

      // Save to File
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_backupFileName');
      await file.writeAsString(jsonString);

      return file.path;
    } catch (e) {
      debugPrint('Backup Export Error: $e');
      rethrow;
    }
  }

  /// Imports data from a JSON file path and restores it to Hive.
  /// WARNING: This clears existing data.
  Future<bool> importBackup(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        debugPrint('Backup file not found at $filePath');
        return false;
      }

      final jsonString = await file.readAsString();
      final Map<String, dynamic> data = jsonDecode(jsonString);

      if (!await LocalStorageService.instance.isInitialized()) {
        await LocalStorageService.instance.init();
      }

      // 1. Restore Users
      if (data.containsKey('users')) {
        final box = await LocalStorageService.instance.openBox('usersBox');
        await box.clear();
        final List<dynamic> users = data['users'];
        for (var u in users) {
          final user = _userFromJson(u);
          await box.put(user.id, user);
        }
      }

      // 2. Restore Projects
      if (data.containsKey('projects')) {
        final box = await LocalStorageService.instance.openBox('projectsBox');
        await box.clear();
        final List<dynamic> projects = data['projects'];
        for (var p in projects) {
          final project = _projectFromJson(p);
          await box.put(project.id, project);
        }
      }

      // 3. Restore Tasks
      if (data.containsKey('tasks')) {
        final box = await LocalStorageService.instance.openBox('tasksBox');
        await box.clear();
        final List<dynamic> tasks = data['tasks'];
        for (var t in tasks) {
          final task = _taskFromJson(t);
          await box.put(task.id, task);
        }
      }

      // Restore others as needed...

      return true;
    } catch (e) {
      debugPrint('Backup Import Error: $e');
      return false;
    }
  }

  // --- Helper Serialization Methods ---

  Map<String, dynamic> _userToJson(UserModel user) {
    return {
      'id': user.id,
      'name': user.name,
      'role': user.role,
      'password': user.password,
      'createdAt': user.createdAt.toIso8601String(),
      'updatedAt': user.updatedAt.toIso8601String(),
    };
  }

  UserModel _userFromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      role: json['role'],
      password: json['password'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> _projectToJson(ProjectModel project) {
    return {
      'id': project.id,
      'title': project.title,
      'description': project.description,
      'progress': project.progress,
      'taskIds': project.taskIds,
      'createdAt': project.createdAt.toIso8601String(),
      'updatedAt': project.updatedAt.toIso8601String(),
    };
  }

  ProjectModel _projectFromJson(Map<String, dynamic> json) {
    return ProjectModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      progress: (json['progress'] as num).toDouble(),
      taskIds: List<int>.from(json['taskIds']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      budget: (json['budget'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> _taskToJson(TaskModel task) {
    return {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'status': task.status,
      'projectId': task.projectId,
      'createdAt': task.createdAt.toIso8601String(),
      'updatedAt': task.updatedAt.toIso8601String(),
    };
  }

  TaskModel _taskFromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      status: json['status'],
      projectId: json['projectId'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
