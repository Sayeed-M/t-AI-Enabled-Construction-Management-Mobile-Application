import 'package:hive/hive.dart';

part 'engineer_assignment_model.g.dart';

@HiveType(typeId: 20)
class EngineerAssignmentModel {
  @HiveField(0)
  final int engineerId;

  @HiveField(1)
  final int projectId;

  @HiveField(2)
  final String role; // 'Lead', 'Site Engineer', 'Safety Officer'

  @HiveField(3)
  final double allocatedBudget;

  EngineerAssignmentModel({
    required this.engineerId,
    required this.projectId,
    required this.role,
    this.allocatedBudget = 0.0,
  });
}
