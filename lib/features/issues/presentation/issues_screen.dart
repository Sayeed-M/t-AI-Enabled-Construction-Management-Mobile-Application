import 'package:flutter/material.dart';

class IssuesScreen extends StatelessWidget {
  const IssuesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Site Issues')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildIssueCard(
            context,
            'Broken Pipe in Block A',
            'Critical',
            'Pending',
            Colors.red,
          ),
          _buildIssueCard(
            context,
            'Cement Delivery Delayed',
            'Medium',
            'Resolved',
            Colors.green,
          ),
          _buildIssueCard(
            context,
            'Electrical Wiring Fault',
            'High',
            'In Progress',
            Colors.orange,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Report Issue Feature - Demo Mode')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildIssueCard(BuildContext context, String title, String priority,
      String status, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.1),
          child: Icon(Icons.warning, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Priority: $priority'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(status,
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}
