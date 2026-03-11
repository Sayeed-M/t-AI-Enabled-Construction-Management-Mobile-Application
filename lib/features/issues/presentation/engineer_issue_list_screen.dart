import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../domain/issue_model.dart'; // Ensure model exists
import 'widgets/issue_card.dart';

class EngineerIssueListScreen extends StatefulWidget {
  const EngineerIssueListScreen({super.key});

  @override
  State<EngineerIssueListScreen> createState() =>
      _EngineerIssueListScreenState();
}

class _EngineerIssueListScreenState extends State<EngineerIssueListScreen> {
  String _filter = 'All'; // All, Open, Resolved
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Site Issues')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/engineerIssueCreate'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children:
                  ['All', 'Open', 'In Progress', 'Resolved'].map((status) {
                final isSelected = _filter == status;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(status),
                    selected: isSelected,
                    onSelected: (val) => setState(() => _filter = status),
                    selectedColor:
                        AppTheme.primaryOrange.withValues(alpha: 0.2),
                    checkmarkColor: AppTheme.primaryOrange,
                  ),
                );
              }).toList(),
            ),
          ),
          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search issues...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          const SizedBox(height: 12),
          // List
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: Hive.box<IssueModel>('issuesBox').listenable(),
              builder: (context, Box<IssueModel> box, _) {
                var issues = box.values.toList();

                // Filter
                if (_filter != 'All') {
                  issues = issues.where((i) => i.status == _filter).toList();
                }

                // Search
                if (_searchQuery.isNotEmpty) {
                  issues = issues
                      .where((i) => i.title
                          .toLowerCase()
                          .contains(_searchQuery.toLowerCase()))
                      .toList();
                }

                if (issues.isEmpty) {
                  return const Center(child: Text('No issues found'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: issues.length,
                  itemBuilder: (context, index) {
                    final issue = issues[index];
                    return IssueCard(
                      title: issue.title,
                      description: issue.description,
                      priority: issue.priority,
                      status: issue.status,
                      date: issue.createdAt,
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/engineerIssueDetail',
                          arguments: issue,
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
}
