import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../domain/issue_model.dart';
import '../../../../core/widgets/priority_tag.dart';
import '../../../../core/widgets/status_chip.dart';
import 'package:hive_flutter/hive_flutter.dart';

class EngineerIssueDetailScreen extends StatefulWidget {
  final IssueModel issue;

  const EngineerIssueDetailScreen({super.key, required this.issue});

  @override
  State<EngineerIssueDetailScreen> createState() =>
      _EngineerIssueDetailScreenState();
}

class _EngineerIssueDetailScreenState extends State<EngineerIssueDetailScreen> {
  late String _status;

  @override
  void initState() {
    super.initState();
    _status = widget.issue.status;
  }

  Future<void> _updateStatus(String newStatus) async {
    setState(() => _status = newStatus);

    final issueBox = Hive.box<IssueModel>('issuesBox');
    final updatedIssue =
        widget.issue.copyWith(status: newStatus); // Ensure copyWith exists
    await issueBox.put(updatedIssue.id, updatedIssue);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Status updated to $newStatus')),
      );
    }
  }

  Future<void> _deleteIssue() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Issue?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirm == true) {
      final issueBox = Hive.box<IssueModel>('issuesBox');
      await issueBox.delete(widget.issue.id);
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Issue Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: _deleteIssue,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                PriorityTag(priority: widget.issue.priority),
                StatusChip(status: _status),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              widget.issue.title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Reported on ${widget.issue.createdAt.toString().split(' ')[0]}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            Text(
              'Description',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(widget.issue.description),
            ),
            const SizedBox(height: 24),
            if (widget.issue.imagePaths.isNotEmpty) ...[
              Text(
                'Photos',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: widget.issue.imagePaths.length,
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(widget.issue.imagePaths[index]),
                      fit: BoxFit.cover,
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
            ],
            Text(
              'Update Status',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: ['Open', 'In Progress', 'Resolved', 'Closed'].map((s) {
                final isSelected = _status == s;
                return ChoiceChip(
                  label: Text(s),
                  selected: isSelected,
                  onSelected: (val) {
                    if (val) _updateStatus(s);
                  },
                  selectedColor: AppTheme.primaryOrange.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.primaryOrange : Colors.black,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading:
                  const Icon(Icons.location_on, color: AppTheme.primaryOrange),
              title: Text(widget.issue.location.isNotEmpty
                  ? widget.issue.location
                  : 'No location data'),
            ),
          ],
        ),
      ),
    );
  }
}
