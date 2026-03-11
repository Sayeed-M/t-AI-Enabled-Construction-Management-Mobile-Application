import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/finance/domain/budget_model.dart';

final budgetServiceProvider = Provider<BudgetService>((ref) {
  return BudgetService();
});

class BudgetService {
  static const String _boxName = 'budgetBox';

  Future<Box<BudgetModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<BudgetModel>(_boxName);
    } else {
      return await Hive.openBox<BudgetModel>(_boxName);
    }
  }

  Future<BudgetModel?> getProjectBudget(int projectId) async {
    final box = await _box;
    try {
      return box.values.firstWhere((b) => b.projectId == projectId);
    } catch (e) {
      return null;
    }
  }

  Future<void> initializeBudget(int projectId, double totalAmount) async {
    final box = await _box;
    final budget = BudgetModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: projectId,
      totalBudget: totalAmount,
      spent: 0.0,
      remaining: totalAmount,
    );
    await box.add(budget);
  }

  Future<void> recordExpense(
      int projectId, double amount, String category) async {
    final box = await _box;
    final budget = box.values.firstWhere(
      (b) => b.projectId == projectId,
      orElse: () => throw Exception('Budget not found for project $projectId'),
    );

    final newSpent = budget.spent + amount;
    final newRemaining = budget.totalBudget - newSpent;
    final newBreakdown = Map<String, double>.from(budget.categoryBreakdown);
    newBreakdown[category] = (newBreakdown[category] ?? 0) + amount;

    // Find key
    final Map<dynamic, BudgetModel> map = box.toMap();
    dynamic keyHelper;
    map.forEach((key, value) {
      if (value.id == budget.id) {
        keyHelper = key;
      }
    });

    if (keyHelper != null) {
      final updated = BudgetModel(
        id: budget.id,
        projectId: projectId,
        totalBudget: budget.totalBudget,
        spent: newSpent,
        remaining: newRemaining,
        categoryBreakdown: newBreakdown,
      );
      await box.put(keyHelper, updated);

      // Verify ProjectModel update happens elsewhere or here?
      // Ideally separate services should prefer event bus or orchestration, but direct Hive update is fine for offline-first MVP.
      // Leaving Project update to ProjectService caller.
    }
  }
}
