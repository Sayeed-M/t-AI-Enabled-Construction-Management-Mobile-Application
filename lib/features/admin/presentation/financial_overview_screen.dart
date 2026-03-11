import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../materials/domain/material_model.dart';
import '../../tools/domain/tool_request_model.dart';

class FinancialOverviewScreen extends StatelessWidget {
  const FinancialOverviewScreen({super.key});

  double _calculateMaterialCosts() {
    final box = Hive.box<MaterialRequestModel>('materialRequestsBox');
    // Since MaterialRequestModel doesn't have estimatedCost,
    // we'll just count approved requests
    return box.values
            .where((r) => r.status == 'approved' || r.status == 'delivered')
            .length *
        500.0;
  }

  double _calculateToolCosts() {
    final box = Hive.box<ToolRequestModel>('toolRequestsBox');
    // Assuming each approved tool request has a standard cost
    return box.values.where((r) => r.status == 'approved').length * 500.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Overview'),
        backgroundColor: Colors.blue,
      ),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<MaterialRequestModel>('materialRequestsBox').listenable(),
        builder: (context, Box<MaterialRequestModel> materialBox, _) {
          return ValueListenableBuilder(
            valueListenable:
                Hive.box<ToolRequestModel>('toolRequestsBox').listenable(),
            builder: (context, Box<ToolRequestModel> toolBox, _) {
              final materialCosts = _calculateMaterialCosts();
              final toolCosts = _calculateToolCosts();
              final totalCosts = materialCosts + toolCosts;

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(Icons.account_balance_wallet,
                              size: 48, color: Colors.blue),
                          const SizedBox(height: 12),
                          const Text(
                            'Total Expenditure',
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '₹${totalCosts.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Cost Breakdown',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  _buildCostCard(
                    'Material Requests',
                    materialCosts,
                    Colors.green,
                    Icons.inventory,
                    materialBox.values
                        .where((r) => r.status == 'approved')
                        .length,
                  ),
                  const SizedBox(height: 12),
                  _buildCostCard(
                    'Tool Requests',
                    toolCosts,
                    Colors.orange,
                    Icons.build,
                    toolBox.values.where((r) => r.status == 'approved').length,
                  ),
                  const SizedBox(height: 24),
                  _buildSummarySection(materialBox, toolBox),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCostCard(
      String title, double amount, Color color, IconData icon, int count) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('$count approved'),
        trailing: Text(
          '₹${amount.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySection(
      Box<MaterialRequestModel> materialBox, Box<ToolRequestModel> toolBox) {
    final pendingMaterials =
        materialBox.values.where((r) => r.status == 'pending').length;
    final pendingTools =
        toolBox.values.where((r) => r.status == 'pending').length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pending Approvals',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPendingItem('Materials', pendingMaterials, Colors.green),
                _buildPendingItem('Tools', pendingTools, Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingItem(String label, int count, Color color) {
    return Column(
      children: [
        Text(
          count.toString(),
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}
