import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/ai/domain/ai_insight_model.dart';

import 'package:flutter/foundation.dart';

final aiServiceProvider = Provider<AIService>((ref) {
  return AIService();
});

class AIService {
  static const String _boxName = 'aiInsightsBox';

  Future<Box<AIInsightModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<AIInsightModel>(_boxName);
    } else {
      return await Hive.openBox<AIInsightModel>(_boxName);
    }
  }

  Future<List<AIInsightModel>> getInsightsForProject(int projectId) async {
    final box = await _box;
    // Mock generation if empty
    if (box.isEmpty) {
      await generateMockInsights(projectId);
    }
    return box.values.where((i) => i.projectId == projectId).toList();
  }

  Future<void> generateMockInsights(int projectId) async {
    final box = await _box;
    final insights = [
      AIInsightModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        projectId: projectId,
        type: 'Material',
        message: 'Cement usage is 10% higher than estimated for this phase.',
        severity: 'Medium',
        predictedValue: '10% Overrun',
        date: DateTime.now(),
        recommendedAction: 'Check mixer efficiency',
      ),
      AIInsightModel(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        projectId: projectId,
        type: 'Productivity',
        message: 'Worker attendance is optimal. Project ahead of schedule.',
        severity: 'Low',
        predictedValue: '+2 Days',
        date: DateTime.now(),
        recommendedAction: 'Maintain current pace',
      ),
    ];
    for (var i in insights) {
      await box.add(i);
    }
  }

  Future<void> analyzeProject(int projectId) async {
    await _box;
    // Clear old auto-generated insights for this project? Or keep history?
    // For now, simple append.

    // 1. Check Materials (Mock Rule)
    try {
      if (Hive.isBoxOpen('materialsInventoryBox')) {
        final materialBox = Hive.box('materialsInventoryBox'); // Dynamic access
        // Ideally use MaterialService but direct box access is faster here or inject service.
        // Rule: If any material < 10, alert.
        for (var key in materialBox.keys) {
          final mat = materialBox.get(key); // Dynamic type
          // Assuming MaterialInventoryModel
          if (mat != null && (mat as dynamic).currentStock < 10) {
            await _addInsight(
                projectId,
                'Material',
                'Low stock for ${(mat as dynamic).name}',
                'High',
                '${(mat as dynamic).currentStock} left',
                'Restock immediately');
          }
        }
      }
    } catch (e) {
      debugPrint('AI Analysis Material Error: $e');
    }

    // 2. Check Attendance (Mock Rule)
    // ...
  }

  Future<void> _addInsight(int projectId, String type, String message,
      String severity, String predicted, String action) async {
    final box = await _box;
    // Check duplicates?
    // Simple add.
    final insight = AIInsightModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      projectId: projectId,
      type: type,
      message: message,
      severity: severity,
      predictedValue: predicted,
      date: DateTime.now(),
      recommendedAction: action,
    );
    await box.add(insight);
  }
}
