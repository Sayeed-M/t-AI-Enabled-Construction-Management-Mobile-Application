import 'package:flutter/material.dart';

class MaterialsScreen extends StatelessWidget {
  const MaterialsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Materials Inventory')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildMaterialCard('Cement Bags', '500 Units', 'In Stock', Colors.green),
          _buildMaterialCard('Steel Rods (10mm)', '200 Units', 'Low Stock', Colors.orange),
          _buildMaterialCard('Bricks', '0 Units', 'Out of Stock', Colors.red),
          _buildMaterialCard('Paint Buckets', '50 Units', 'In Stock', Colors.green),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add Material Feature - Demo Mode')),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMaterialCard(String name, String quantity, String status, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(Icons.inventory_2, color: Colors.blue[700]),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(quantity),
        trailing: Text(
          status,
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
