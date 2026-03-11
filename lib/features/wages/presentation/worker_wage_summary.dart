import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../worker/domain/worker_model.dart';
import '../../attendance/domain/worker_attendance_model.dart';
import '../domain/worker_wage_model.dart';
import '../data/wage_service.dart';

class WorkerWageSummaryScreen extends StatefulWidget {
  const WorkerWageSummaryScreen({super.key});

  @override
  State<WorkerWageSummaryScreen> createState() =>
      _WorkerWageSummaryScreenState();
}

class _WorkerWageSummaryScreenState extends State<WorkerWageSummaryScreen> {
  String _selectedPeriod = 'This Month';
  final _wageService = WageService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wage Summary'),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedPeriod,
              decoration: const InputDecoration(
                labelText: 'Period',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              items: ['This Week', 'This Month', 'Last Month']
                  .map((period) => DropdownMenuItem(
                        value: period,
                        child: Text(period),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedPeriod = value!;
                });
              },
            ),
          ),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<WorkerModel>('workersBox').listenable(),
              builder: (context, Box<WorkerModel> workerBox, _) {
                return ValueListenableBuilder(
                  valueListenable:
                      Hive.box<WorkerWageModel>('workerWagesBox').listenable(),
                  builder: (context, Box<WorkerWageModel> wageBox, _) {
                    return ValueListenableBuilder(
                      valueListenable:
                          Hive.box<WorkerAttendanceModel>('workerAttendanceBox')
                              .listenable(),
                      builder: (context,
                          Box<WorkerAttendanceModel> attendanceBox, _) {
                        final workers = workerBox.values.toList();

                        if (workers.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.people_outline,
                                    size: 64, color: Colors.grey),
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

                            final attendance = _getPeriodAttendance(
                              attendanceBox.values
                                  .where((a) => a.workerId == workerId)
                                  .toList(),
                            );

                            final summary =
                                _calculateWageSummary(wage, attendance);

                            return _buildWorkerWageCard(worker, wage, summary);
                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<WorkerAttendanceModel> _getPeriodAttendance(
      List<WorkerAttendanceModel> allAttendance) {
    final now = DateTime.now();
    DateTime startDate;
    DateTime endDate = now;

    switch (_selectedPeriod) {
      case 'This Week':
        startDate = now.subtract(Duration(days: now.weekday - 1));
        break;
      case 'This Month':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'Last Month':
        startDate = DateTime(now.year, now.month - 1, 1);
        endDate = DateTime(now.year, now.month, 0);
        break;
      default:
        startDate = DateTime(now.year, now.month, 1);
    }

    return allAttendance.where((a) {
      return a.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          a.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }

  Map<String, double> _calculateWageSummary(
    WorkerWageModel wage,
    List<WorkerAttendanceModel> attendance,
  ) {
    final totalHours = _wageService.calculateTotalHours(attendance);
    final totalWage = _calculateTotalWage(wage, totalHours, attendance.length);

    return {
      'totalHours': totalHours,
      'totalDays': attendance.length.toDouble(),
      'totalWage': totalWage,
    };
  }

  double _calculateTotalWage(
      WorkerWageModel wage, double totalHours, int totalDays) {
    switch (wage.wageType) {
      case 'Hourly':
        return totalHours * wage.baseRate;
      case 'Daily':
        return totalDays * wage.baseRate;
      case 'Monthly':
        return wage.baseRate;
      default:
        return 0.0;
    }
  }

  Widget _buildWorkerWageCard(
    WorkerModel worker,
    WorkerWageModel wage,
    Map<String, double> summary,
  ) {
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
                  backgroundColor: Colors.green.shade100,
                  radius: 24,
                  child: Text(
                    worker.name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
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
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        worker.skillType,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    wage.wageType,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem(
                    'Days Worked',
                    summary['totalDays']!.toStringAsFixed(0),
                    Icons.event,
                    Colors.orange,
                  ),
                ),
                Expanded(
                  child: _buildSummaryItem(
                    'Total Hours',
                    summary['totalHours']!.toStringAsFixed(1),
                    Icons.access_time,
                    Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Wage',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${wage.currency} ${summary['totalWage']!.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Rate: ${wage.currency} ${wage.baseRate.toStringAsFixed(2)}/${wage.wageType.toLowerCase()}',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(
      String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, size: 32, color: color),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
