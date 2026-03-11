import 'package:flutter/material.dart';
import 'widgets/document_tile.dart';

class ClientDocumentViewerScreen extends StatelessWidget {
  const ClientDocumentViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Dummy Data
    final documents = [
      {'name': 'Ground_Floor_Plan.pdf', 'date': '2 Days ago', 'isPdf': true},
      {'name': 'Site_Photos_Oct.jpg', 'date': '5 Days ago', 'isPdf': false},
      {
        'name': 'Structural_Drawing_v2.pdf',
        'date': '1 Week ago',
        'isPdf': true
      },
      {'name': 'Contract_Agreement.pdf', 'date': '2 Weeks ago', 'isPdf': true},
      {'name': 'Kitchen_Design_3D.png', 'date': '3 Weeks ago', 'isPdf': false},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Documents')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: documents.length,
        itemBuilder: (context, index) {
          final doc = documents[index];
          return DocumentTile(
            fileName: doc['name'] as String,
            date: doc['date'] as String,
            isPdf: doc['isPdf'] as bool,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening Document Preview...')));
            },
          );
        },
      ),
    );
  }
}
