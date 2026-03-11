import 'package:hive/hive.dart';

part 'sync_action_model.g.dart';

@HiveType(typeId: 40)
class SyncActionModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String actionType; // 'CREATE_TASK', 'UPDATE_STATUS', etc.

  @HiveField(2)
  final String payload; // JSON string of data

  @HiveField(3)
  final DateTime timestamp;

  @HiveField(4)
  final int retryCount;

  SyncActionModel({
    required this.id,
    required this.actionType,
    required this.payload,
    required this.timestamp,
    this.retryCount = 0,
  });
}
