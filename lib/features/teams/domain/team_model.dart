import 'package:hive/hive.dart';

part 'team_model.g.dart';

@HiveType(typeId: 15)
class TeamModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String teamName;

  @HiveField(2)
  final int projectId;

  @HiveField(3)
  final int engineerId; // Lead

  @HiveField(4)
  final List<int> memberIds; // Worker IDs

  @HiveField(5)
  final String currentGoal;

  @HiveField(6)
  final DateTime createdAt;

  TeamModel({
    required this.id,
    required this.teamName,
    required this.projectId,
    required this.engineerId,
    required this.memberIds,
    required this.currentGoal,
    required this.createdAt,
  });
}
