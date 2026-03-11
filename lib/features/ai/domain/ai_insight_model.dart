import 'package:hive/hive.dart';

part 'ai_insight_model.g.dart';

@HiveType(typeId: 32)
class AIInsightModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int projectId;

  @HiveField(2)
  final String
      type; // 'Material', 'Productivity', 'Attendance', 'Budget', 'Delay'

  @HiveField(3)
  final String message;

  @HiveField(4)
  final String severity; // 'Low', 'Medium', 'Critical'

  @HiveField(5)
  final String? predictedValue; // e.g., Days delayed, Amount over budget

  @HiveField(6)
  final DateTime date;

  @HiveField(7)
  final String recommendedAction;

  AIInsightModel({
    required this.id,
    required this.projectId,
    required this.type,
    required this.message,
    required this.severity,
    required this.date,
    this.predictedValue,
    this.recommendedAction = '',
  });
}
