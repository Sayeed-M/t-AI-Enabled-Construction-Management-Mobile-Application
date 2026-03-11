import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../projects/domain/project_model.dart';

class FinancialOverviewScreen extends StatelessWidget {
  const FinancialOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Financial Overview')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<ProjectModel>('projectsBox').listenable(),
        builder: (context, Box<ProjectModel> box, _) {
          final projects = box.values.toList();

          double totalBudget = 0;
          double totalSpent = 0;

          for (var p in projects) {
            totalBudget += p.budget;
            totalSpent += p.budgetUsed;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryCard(context, 'Total Budget',
                          '₹${totalBudget.toStringAsFixed(2)}', Colors.blue),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSummaryCard(
                          context,
                          'Total Spent',
                          '₹${totalSpent.toStringAsFixed(2)}',
                          totalSpent > totalBudget ? Colors.red : Colors.green),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Project Breakdown
                const Text('Project Breakdown',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),

                ...projects.map((p) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: p.budget > 0
                                  ? (p.budgetUsed / p.budget).clamp(0.0, 1.0)
                                  : 0,
                              backgroundColor: Colors.grey.shade200,
                              color: p.budgetUsed > p.budget
                                  ? Colors.red
                                  : Colors.blue,
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                    'Spent: ₹${p.budgetUsed.toStringAsFixed(2)}'),
                                Text('Budget: ₹${p.budget.toStringAsFixed(2)}'),
                              ],
                            )
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(
      BuildContext context, String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
