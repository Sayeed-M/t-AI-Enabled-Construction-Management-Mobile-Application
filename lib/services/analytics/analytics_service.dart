import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/projects/domain/project_model.dart';
import '../../features/finance/domain/budget_model.dart';

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService();
});

class AnalyticsService {
  Future<Map<String, double>> getProjectCompletionStats() async {
    // Mock or calc from ProjectBox
    if (!Hive.isBoxOpen('projectsBox')) {
      return {'Avg Project Completion': 0.0};
    }

    final box = Hive.box<ProjectModel>('projectsBox');
    if (box.isEmpty) {
      return {'Avg Project Completion': 0.0};
    }

    double totalProgress = 0;
    for (var p in box.values) {
      totalProgress += p.progress;
    }
    return {
      'Avg Project Completion': (totalProgress / box.length) * 100,
      'Active Projects':
          box.values.where((p) => p.status == 'active').length.toDouble(),
    };
  }

  Future<Map<String, double>> getFinancialStats() async {
    if (!Hive.isBoxOpen('budgetBox')) {
      return {'Total Budget': 0, 'Total Spent': 0, 'Variance': 0};
    }
    final box = Hive.box<BudgetModel>('budgetBox');

    double totalBudget = 0;
    double totalSpent = 0;

    for (var b in box.values) {
      totalBudget += b.totalBudget;
      totalSpent += b.spent;
    }

    return {
      'Total Budget': totalBudget,
      'Total Spent': totalSpent,
      'Variance': totalBudget - totalSpent,
    };
  }
}
