import 'package:flutter/material.dart';

/// TEMPORARY STUB - This screen has 25+ model field mismatches
/// Needs complete rewrite to match actual TeamModel and WorkerModel fields
/// See: error_fixing_summary.md for details
class TeamManagementScreen extends StatelessWidget {
  const TeamManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Team Management'),
        backgroundColor: Colors.blue,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.groups, size: 64, color: Colors.purple),
              SizedBox(height: 16),
              Text(
                'Team Management',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text('This screen is under development',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                  textAlign: TextAlign.center),
              SizedBox(height: 16),
              Text(
                'The team management screen needs to be rewritten\nto match the actual TeamModel and WorkerModel structures.',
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
