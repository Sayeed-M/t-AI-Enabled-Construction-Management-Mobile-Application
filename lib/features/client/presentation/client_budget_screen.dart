import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../../projects/domain/project_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class ClientBudgetScreen extends ConsumerWidget {
  const ClientBudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budget Overview')),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<ProjectModel>('projectsBox').listenable(),
        builder: (context, Box<ProjectModel> box, _) {
          final authState = ref.watch(authProvider);
          final clientUser = authState.value;

          if (clientUser == null) {
            return const Center(child: Text("Please login"));
          }

          final projects =
              box.values.where((p) => p.clientId == clientUser.id).toList();
          if (projects.isEmpty) {
            return const Center(child: Text("No projects found"));
          }
          final project = projects.first;

          final currency = NumberFormat.currency(
              locale: 'en_IN', symbol: '₹', decimalDigits: 0);
          final progress =
              project.budget > 0 ? project.budgetUsed / project.budget : 0.0;
          final remaining = project.budget - project.budgetUsed;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Total Summary
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.grey.withValues(alpha: 0.1),
                          blurRadius: 10)
                    ],
                  ),
                  child: Column(
                    children: [
                      Text('Total Budget',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 14)),
                      const SizedBox(height: 8),
                      Text(currency.format(project.budget),
                          style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87)),
                      const SizedBox(height: 24),
                      Stack(
                        children: [
                          Container(
                              height: 20,
                              decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(10))),
                          FractionallySizedBox(
                            widthFactor: progress.clamp(0.0, 1.0),
                            child: Container(
                              height: 20,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  Colors.orange.shade400,
                                  Colors.red.shade400
                                ]),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(currency.format(project.budgetUsed),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange)),
                                const Text('Used',
                                    style: TextStyle(
                                        fontSize: 10, color: Colors.grey)),
                              ]),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(currency.format(remaining),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green)),
                                const Text('Remaining',
                                    style: TextStyle(
                                        fontSize: 10, color: Colors.grey)),
                              ]),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Spending Breakdown (Mocked)
                const Text('Spending Breakdown',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildExpenseItem(
                    'Steel & Iron', 600000, 80000, Colors.blueGrey),
                _buildExpenseItem('Cement', 150000, 20000, Colors.grey),
                _buildExpenseItem(
                    'Labor Charges', 120000, 100000, Colors.orange),
                _buildExpenseItem(
                    'Sand & Aggregates', 45000, 50000, Colors.brown),

                const SizedBox(height: 24),
                // 3. AI Alert
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.red.shade100)),
                  child: Row(
                    children: [
                      Icon(Icons.warning_amber_rounded,
                          color: Colors.red.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text(
                              "AI Insight: Steel usage is 12% higher than estimated for this phase.",
                              style: TextStyle(
                                  color: Colors.red.shade900, fontSize: 13))),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildExpenseItem(
      String title, double amount, double budget, Color color) {
    final currency = NumberFormat.compactCurrency(symbol: '₹', locale: 'en_IN');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade100)),
      child: Row(
        children: [
          Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.category, color: color, size: 20)),
          const SizedBox(width: 16),
          Expanded(
              child: Text(title,
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Text(currency.format(amount),
              style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
