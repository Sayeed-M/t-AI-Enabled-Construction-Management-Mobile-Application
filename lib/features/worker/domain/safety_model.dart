import 'package:hive/hive.dart';

part 'safety_model.g.dart';

@HiveType(typeId: 9)
class SafetyModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int workerId;

  @HiveField(2)
  final String projectId;

  @HiveField(3)
  final Map<String, bool> checklistItems; // "Helmet": true, "Boots": false

  @HiveField(4)
  final DateTime createdAt;

  SafetyModel({
    required this.id,
    required this.workerId,
    required this.projectId,
    required this.checklistItems,
    required this.createdAt,
  });
}
