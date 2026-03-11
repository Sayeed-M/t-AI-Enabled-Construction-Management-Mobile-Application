import 'package:flutter/material.dart';
import '../../projects/domain/project_model.dart';
import 'client_messages_screen.dart';
import 'client_files_screen.dart';

class ClientProjectDetailScreen extends StatefulWidget {
  final ProjectModel project;
  const ClientProjectDetailScreen({super.key, required this.project});

  @override
  State<ClientProjectDetailScreen> createState() =>
      _ClientProjectDetailScreenState();
}

class _ClientProjectDetailScreenState extends State<ClientProjectDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.project.title),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Files'),
            Tab(text: 'Messages'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(theme),
          // Files Tab (Filtered by Project)
          ClientFilesScreen(projectId: widget.project.id.toString()),
          // Messages Tab (Filtered by Project)
          ClientMessagesScreen(projectId: widget.project.id.toString()),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Project Details',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(widget.project.description),
          const SizedBox(height: 24),
          Text('Progress',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: widget.project.progress,
            minHeight: 12,
            borderRadius: BorderRadius.circular(6),
          ),
          const SizedBox(height: 8),
          Text('${(widget.project.progress * 100).toInt()}% Completed'),
          const SizedBox(height: 24),
          Text('Key Milestones',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...widget.project.milestones.map((m) => ListTile(
                leading: Icon(
                  m.status == 'Approved'
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  color: m.status == 'Approved' ? Colors.green : Colors.grey,
                ),
                title: Text(m.title),
                subtitle: Text(m.status),
                trailing: Text('\$${m.amount}'),
              )),
        ],
      ),
    );
  }
}
