import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/auth/domain/user_model.dart';
import '../../features/projects/domain/project_model.dart';
import '../../features/tasks/domain/task_model.dart';
import '../../features/attendance/domain/attendance_model.dart';
import '../../features/reports/domain/report_model.dart';
import '../../features/materials/domain/material_model.dart';
import '../../features/issues/domain/issue_model.dart';
import '../../features/tools/domain/tool_request_model.dart';
import '../../features/finance/domain/finance_request_model.dart';
import '../../features/worker/domain/points_model.dart';
import '../../features/tools/domain/tool_model.dart';
import '../../features/materials/domain/material_inventory_model.dart';

/// Service to handle all local storage operations using Hive.
class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();

  /// Singleton instance of [LocalStorageService]
  static LocalStorageService get instance => _instance;

  // Private constructor
  LocalStorageService._internal();

  bool _isInitialized = false;

  /// Initializes Hive and registers all adapters.
  /// Must be called before checking [isInitialized] or performing operations.
  Future<void> init() async {
    if (_isInitialized) {
      debugPrint('LocalStorageService: Already initialized');
      return;
    }

    debugPrint('LocalStorageService: Initializing Hive...');
    try {
      await Hive.initFlutter();

      // Register Adapters
      debugPrint('LocalStorageService: Registering Adapters...');

      _registerAdapterSafe(UserModelAdapter());
      _registerAdapterSafe(ProjectModelAdapter());
      _registerAdapterSafe(TaskModelAdapter());

      try {
        _registerAdapterSafe(AttendanceModelAdapter());
      } catch (e) {
        debugPrint('AttendanceAdapter error or generic issue: $e');
      }

      try {
        _registerAdapterSafe(ReportModelAdapter());
      } catch (e) {
        debugPrint('ReportAdapter error or generic issue: $e');
      }

      _registerAdapterSafe(MaterialRequestModelAdapter());
      _registerAdapterSafe(IssueModelAdapter());
      _registerAdapterSafe(ToolRequestModelAdapter());
      _registerAdapterSafe(FinanceRequestModelAdapter());
      _registerAdapterSafe(PointsModelAdapter());
      _registerAdapterSafe(ToolModelAdapter());
      _registerAdapterSafe(MaterialInventoryModelAdapter());

      // Open all necessary boxes with TYPES
      debugPrint('LocalStorageService: Opening Boxes...');

      // IMPORTANT: Open boxes with their specific types to allow Hive.box<Type>() usage later
      await _openBoxTyped<UserModel>('usersBox');
      await _openBoxTyped<ProjectModel>('projectsBox');
      await _openBoxTyped<TaskModel>('tasksBox');
      await _openBoxTyped<AttendanceModel>('attendanceBox');
      await _openBoxTyped<ReportModel>('reportsBox');

      // Open new boxes with specific types
      await _openBoxTyped<MaterialRequestModel>('materialsBox');
      await _openBoxTyped<IssueModel>('issuesBox');
      await _openBoxTyped<ToolRequestModel>('toolRequestsBox');
      await _openBoxTyped<FinanceRequestModel>('financeRequestsBox');
      await _openBoxTyped<PointsModel>('pointsBox');
      await _openBoxTyped<ToolModel>('toolsInventoryBox');
      await _openBoxTyped<MaterialInventoryModel>('materialsInventoryBox');

      _isInitialized = true;
      debugPrint('LocalStorageService: Initialization Complete');
    } catch (e, stack) {
      debugPrint('LocalStorageService: FATAL ERROR during init: $e\n$stack');
      rethrow;
    }
  }

  void _registerAdapterSafe<T>(TypeAdapter<T> adapter) {
    if (!Hive.isAdapterRegistered(adapter.typeId)) {
      Hive.registerAdapter(adapter);
    } else {
      debugPrint('Adapter for TypeId ${adapter.typeId} already registered.');
    }
  }

  Future<void> _openBoxTyped<T>(String name) async {
    try {
      if (Hive.isBoxOpen(name)) {
        debugPrint('Box $name already open. Skipping open.');
        return;
      }
      await Hive.openBox<T>(name);
      debugPrint('Box<${T.toString()}> opened: $name');
    } catch (e) {
      debugPrint(
          'Failed to open box $name: $e. Attempting to delete and recreate...');
      try {
        // Try to close if it thinks it's open but failed? No, just delete.
        if (Hive.isBoxOpen(name)) {
          await Hive.box(name).close(); // Attempt close before delete
        }
        await Hive.deleteBoxFromDisk(name);
        await Hive.openBox<T>(name);
        debugPrint('Box $name recovered (deleted and recreated).');
      } catch (e2) {
        debugPrint('FATAL: Failed fallback open for $name: $e2');
        // Final fallback: try opening as dynamic just to not crash app
        try {
          await Hive.openBox(name);
        } catch (e3) {
          debugPrint('Critical Failure opening box $name: $e3');
        }
      }
    }
  }

  /// Checks if the service and Hive have been initialized.
  Future<bool> isInitialized() async {
    return _isInitialized;
  }

  /// Opens a Hive box by name (Generic/Dynamic).
  /// Returns the opened [Box].
  Future<Box> openBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      return Hive.box(name);
    }
    return await Hive.openBox(name);
  }

  /// Adds a new item to the specified box.
  Future<void> addItem<T>(String boxName, T item) async {
    final box = Hive.isBoxOpen(boxName)
        ? Hive.box(boxName)
        : await Hive.openBox(boxName);
    await box.add(item);
  }

  /// Updates or adds an item with a specific key.
  Future<void> updateItem<T>(String boxName, int key, T item) async {
    final box = Hive.isBoxOpen(boxName)
        ? Hive.box(boxName)
        : await Hive.openBox(boxName);
    await box.put(key, item);
  }

  /// Deletes an item by its key.
  Future<void> deleteItem(String boxName, int key) async {
    final box = Hive.isBoxOpen(boxName)
        ? Hive.box(boxName)
        : await Hive.openBox(boxName);
    await box.delete(key);
  }

  /// Retrieves all items from a box.
  List<T> getAll<T>(String boxName) {
    if (!Hive.isBoxOpen(boxName)) {
      return [];
    }
    final box = Hive.box(boxName);
    return box.values.cast<T>().toList();
  }
}
