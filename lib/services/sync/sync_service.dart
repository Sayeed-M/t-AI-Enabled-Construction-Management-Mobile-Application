import 'dart:async';
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import '../../features/sync/domain/sync_action_model.dart';

final syncServiceProvider = Provider<SyncService>((ref) {
  return SyncService();
});

class SyncService {
  static const String _boxName = 'syncActionsBox';
  // ignore: unused_field
  Timer? _syncTimer;

  SyncService() {
    _initSync();
  }

  void _initSync() {
    // ignore: unused_local_variable
    _syncTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      syncData();
    });
  }

  Future<Box<SyncActionModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<SyncActionModel>(_boxName);
    } else {
      return await Hive.openBox<SyncActionModel>(_boxName);
    }
  }

  Future<void> queueAction(
      String actionType, Map<String, dynamic> payload) async {
    final box = await _box;
    final action = SyncActionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      actionType: actionType,
      payload: jsonEncode(payload),
      timestamp: DateTime.now(),
    );
    await box.put(action.id, action);
    // print('Action Queued: $actionType');
  }

  Future<void> syncData() async {
    // print('Syncing data...');
    // Mock Connectivity Check
    // if (!isOnline) return; // Mocking online

    final box = await _box;
    if (box.isEmpty) {
      // print('Sync Complete: No pending actions.');
      return;
    }

    // Iterate and Process
    // Using keys to allow deletion during iteration if needed, or better, copy values.
    final actions = box.values.toList();
    for (var action in actions) {
      try {
        await _processAction(action);
        await box.delete(action.id);
      } catch (e) {
        debugPrint('Failed to sync action ${action.id}: $e');
        // Optional: Increment retry count
      }
    }
    debugPrint('Sync Cycle Finished.');
  }

  Future<void> _processAction(SyncActionModel action) async {
    // Logic to call actual backend API based on actionType
    await Future.delayed(const Duration(milliseconds: 500)); // Mock API delay
    debugPrint(
        'Processed: ${action.actionType} with payload ${action.payload}');
  }
}
