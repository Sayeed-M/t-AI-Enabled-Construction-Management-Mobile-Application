import 'package:hive/hive.dart';

part 'daily_report_model.g.dart';

@HiveType(typeId: 30)
class DailyReportModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int projectId;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final String attendanceSummary;

  @HiveField(4)
  final List<String> tasksCompleted; // Task IDs or descriptions

  @HiveField(5)
  final List<String> materialsUsed; // Description of usage

  @HiveField(6)
  final List<String> issues;

  @HiveField(7)
  final List<String> photos;

  @HiveField(8)
  final Map<String, dynamic> weatherData;

  @HiveField(9)
  final List<String> aiInsights;

  DailyReportModel({
    required this.id,
    required this.projectId,
    required this.date,
    required this.attendanceSummary,
    this.tasksCompleted = const [],
    this.materialsUsed = const [],
    this.issues = const [],
    this.photos = const [],
    this.weatherData = const {},
    this.aiInsights = const [],
  });
}
