import 'package:hive/hive.dart';

part 'points_model.g.dart';

@HiveType(typeId: 22)
class PointsModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String workerId;

  @HiveField(2)
  final int points;

  @HiveField(3)
  final String reason; // e.g., "Task Completion", "Bonus"

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final String? relatedTaskId;

  PointsModel({
    required this.id,
    required this.workerId,
    required this.points,
    required this.reason,
    required this.timestamp,
    this.relatedTaskId,
  });
}
