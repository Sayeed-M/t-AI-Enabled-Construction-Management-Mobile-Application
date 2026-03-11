import 'package:hive/hive.dart';

part 'demo_story_model.g.dart';

@HiveType(typeId: 200)
class DemoStoryModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String projectName;

  @HiveField(3)
  final List<String> actors;

  @HiveField(4)
  final List<String> roles;

  @HiveField(5)
  final String projectBudget;

  @HiveField(6)
  final String dailyCosts;

  @HiveField(7)
  final String storyBody;

  @HiveField(8)
  final Map<String, String>? costTable;

  @HiveField(9)
  final String? clientRemarks;

  @HiveField(10)
  final String? engineerNotes;

  @HiveField(11)
  final String? aiPredictions;

  @HiveField(12)
  final List<String> tags;

  @HiveField(13)
  final DateTime createdAt;

  DemoStoryModel({
    required this.id,
    required this.title,
    required this.projectName,
    required this.actors,
    required this.roles,
    required this.projectBudget,
    required this.dailyCosts,
    required this.storyBody,
    this.costTable,
    this.clientRemarks,
    this.engineerNotes,
    this.aiPredictions,
    required this.tags,
    required this.createdAt,
  });
}
