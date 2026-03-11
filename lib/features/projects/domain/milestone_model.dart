import 'package:hive/hive.dart';

part 'milestone_model.g.dart';

@HiveType(typeId: 6)
class MilestoneModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String status; // Pending, Approved, Rejected

  @HiveField(4)
  final double amount;

  @HiveField(5)
  final DateTime dueDate;

  @HiveField(6)
  final DateTime? approvedAt;

  MilestoneModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.amount,
    required this.dueDate,
    this.approvedAt,
  });
}
