import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../domain/finance_request_model.dart';
import 'package:intl/intl.dart';

class FinanceRequestsScreen extends StatefulWidget {
  final bool isEmbedded;
  const FinanceRequestsScreen({super.key, this.isEmbedded = false});

  @override
  State<FinanceRequestsScreen> createState() => _FinanceRequestsScreenState();
}

class _FinanceRequestsScreenState extends State<FinanceRequestsScreen> {
  Future<void> _seedMockData() async {
    final box = Hive.box<FinanceRequestModel>('financeRequestsBox');
    if (box.isEmpty) {
      final now = DateTime.now();
      await box.put(
          '1',
          FinanceRequestModel(
            id: '1',
            title: 'Cement Purchase',
            amount: 5000.0,
            requesterId: '101',
            requesterName: 'Azeem (Site Engineer)',
            reason: 'Emergency cement requirement for Slab 2',
            status: 'pending',
            requestedAt: now.subtract(const Duration(hours: 4)),
          ));
      await box.put(
          '2',
          FinanceRequestModel(
            id: '2',
            title: 'Labor Weekly Payment',
            amount: 12000.0,
            requesterId: '102',
            requesterName: 'Sarah (HR)',
            reason: 'Weekly wages for Project B workers',
            status: 'pending',
            requestedAt: now.subtract(const Duration(days: 1)),
          ));
    }
  }

  @override
  void initState() {
    super.initState();
    _seedMockData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widget.isEmbedded
          ? null
          : AppBar(title: const Text('Finance Requests')),
      body: ValueListenableBuilder(
        valueListenable:
            Hive.box<FinanceRequestModel>('financeRequestsBox').listenable(),
        builder: (context, Box<FinanceRequestModel> box, _) {
          final requests = box.values.toList()
            ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

          if (requests.isEmpty) {
            return const Center(child: Text('No finance requests found'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.attach_money,
                                color: Colors.green),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(req.title,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16)),
                                Text(
                                  DateFormat('MMM d, h:mm a')
                                      .format(req.requestedAt),
                                  style: TextStyle(
                                      color: Colors.grey[600], fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${req.amount.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.blueGrey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 8),
                      Text('Requester: ${req.requesterName}'),
                      const SizedBox(height: 4),
                      Text('Reason: ${req.reason}',
                          style: TextStyle(color: Colors.grey[700])),
                      const SizedBox(height: 16),
                      if (req.status == 'pending')
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () {
                                final updated = req.copyWith(
                                    status: 'rejected',
                                    decisionDate: DateTime.now());
                                box.put(req.id, updated);
                              },
                              style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red),
                              child: const Text('Reject'),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton(
                              onPressed: () {
                                final updated = req.copyWith(
                                    status: 'approved',
                                    decisionDate: DateTime.now());
                                box.put(req.id, updated);
                              },
                              style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white),
                              child: const Text('Approve'),
                            ),
                          ],
                        )
                      else
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: req.status == 'approved'
                                  ? Colors.green.withValues(alpha: 0.1)
                                  : Colors.red.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              req.status.toUpperCase(),
                              style: TextStyle(
                                color: req.status == 'approved'
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
