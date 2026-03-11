import 'package:flutter/material.dart';

class DocumentTile extends StatelessWidget {
  final String fileName;
  final String date;
  final VoidCallback onTap;
  final bool isPdf;

  const DocumentTile({
    super.key,
    required this.fileName,
    required this.date,
    required this.onTap,
    this.isPdf = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isPdf ? Icons.picture_as_pdf : Icons.image,
                size: 40,
                color: isPdf ? Colors.red : Colors.blue,
              ),
              const SizedBox(height: 8),
              Text(
                fileName,
                style: const TextStyle(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                date,
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
