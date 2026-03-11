import 'package:flutter/material.dart';

/// TEMPORARY STUB - This screen has 18+ model field mismatches
/// Needs complete rewrite to match actual WorkerWageModel fields
/// See: error_fixing_summary.md for details
class WorkerWageSummaryScreen extends StatelessWidget {
  const WorkerWageSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wage Summary'),
        backgroundColor: Colors.blue,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.account_balance_wallet, size: 64, color: Colors.green),
              SizedBox(height: 16),
              Text(
                'Worker Wage Summary',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'This screen is under development',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              Text(
                'The wage summary screen needs to be rewritten\nto match the actual WorkerWageModel structure.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
