import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 34)
class BudgetModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int projectId;

  @HiveField(2)
  final double totalBudget;

  @HiveField(3)
  final double spent;

  @HiveField(4)
  final double remaining;

  @HiveField(5)
  final Map<String, double>
      categoryBreakdown; // 'Materials': 5000, 'Labor': 2000

  BudgetModel({
    required this.id,
    required this.projectId,
    required this.totalBudget,
    required this.spent,
    required this.remaining,
    this.categoryBreakdown = const {},
  });
}
