import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../worker/domain/worker_model.dart';
import '../domain/worker_wage_model.dart';

class WageConfigScreen extends StatefulWidget {
  const WageConfigScreen({super.key});

  @override
  State<WageConfigScreen> createState() => _WageConfigScreenState();
}

class _WageConfigScreenState extends State<WageConfigScreen> {
  String _selectedWageType = 'Hourly';
  final _baseRateController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wage Configuration'),
        backgroundColor: Colors.blue,
      ),
      body: ValueListenableBuilder(
        valueListenable: Hive.box<WorkerModel>('workersBox').listenable(),
        builder: (context, Box<WorkerModel> workerBox, _) {
          return ValueListenableBuilder(
            valueListenable:
                Hive.box<WorkerWageModel>('workerWagesBox').listenable(),
            builder: (context, Box<WorkerWageModel> wageBox, _) {
              final workers = workerBox.values.toList();

              if (workers.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_off, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No workers found'),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: workers.length,
                itemBuilder: (context, index) {
                  final worker = workers[index];
                  final workerId = int.tryParse(worker.id) ?? 0;
                  final wage = wageBox.values.firstWhere(
                    (w) => w.workerId == workerId,
                    orElse: () => WorkerWageModel(
                      workerId: workerId,
                      wageType: 'Daily',
                      baseRate: worker.dailySalary,
                      updatedAt: DateTime.now(),
                    ),
                  );

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.blue.shade100,
                                child: Text(
                                  worker.name[0].toUpperCase(),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      worker.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      worker.skillType,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoColumn(
                                  'Wage Type',
                                  wage.wageType,
                                  Icons.category,
                                ),
                              ),
                              Expanded(
                                child: _buildInfoColumn(
                                  'Base Rate',
                                  '${wage.currency} ${wage.baseRate.toStringAsFixed(2)}',
                                  Icons.attach_money,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoColumn(
                                  'Overtime Rate',
                                  '${wage.currency} ${wage.overtimeRate.toStringAsFixed(2)}',
                                  Icons.access_time,
                                ),
                              ),
                              Expanded(
                                child: _buildInfoColumn(
                                  'Last Updated',
                                  _formatDate(wage.updatedAt),
                                  Icons.update,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _showEditDialog(worker, wage),
                            icon: const Icon(Icons.edit),
                            label: const Text('Edit Wage Config'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 40),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoColumn(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: Colors.grey[600]),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showEditDialog(WorkerModel worker, WorkerWageModel wage) {
    _baseRateController.text = wage.baseRate.toString();
    _selectedWageType = wage.wageType;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Edit Wage for ${worker.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _selectedWageType,
                decoration: const InputDecoration(
                  labelText: 'Wage Type',
                  border: OutlineInputBorder(),
                ),
                items: ['Hourly', 'Daily', 'Monthly']
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(type),
                        ))
                    .toList(),
                onChanged: (value) {
                  setDialogState(() {
                    _selectedWageType = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _baseRateController,
                decoration: const InputDecoration(
                  labelText: 'Base Rate',
                  border: OutlineInputBorder(),
                  prefixText: '\$ ',
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final workerId = int.tryParse(worker.id) ?? 0;
                final baseRate =
                    double.tryParse(_baseRateController.text) ?? 0.0;

                final updatedWage = WorkerWageModel(
                  workerId: workerId,
                  wageType: _selectedWageType,
                  baseRate: baseRate,
                  overtimeRate: wage.overtimeRate,
                  currency: wage.currency,
                  updatedAt: DateTime.now(),
                );

                Hive.box<WorkerWageModel>('workerWagesBox')
                    .put(workerId, updatedWage);
                Navigator.pop(context);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Wage configuration updated')),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _baseRateController.dispose();
    super.dispose();
  }
}
