import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../domain/project_model.dart';
import '../../../../core/widgets/status_chip.dart';

class EngineerProjectDetailScreen extends StatefulWidget {
  final ProjectModel project;

  const EngineerProjectDetailScreen({super.key, required this.project});

  @override
  State<EngineerProjectDetailScreen> createState() =>
      _EngineerProjectDetailScreenState();
}

class _EngineerProjectDetailScreenState
    extends State<EngineerProjectDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              expandedHeight: 200.0,
              floating: false,
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  widget.project.name,
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(
                      color: AppTheme.primaryOrange,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 60,
                      left: 16,
                      right: 16,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          StatusChip(status: widget.project.status),
                          const SizedBox(height: 8),
                          Text(
                            widget.project.location,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                  'Progress: ${(widget.project.progress * 100).toInt()}%',
                                  style: const TextStyle(color: Colors.white)),
                              // Engineer AI Insight button
                              InkWell(
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'AI Analysis: Project is on track.')));
                                },
                                child: const Row(
                                  children: [
                                    Icon(Icons.auto_awesome,
                                        color: Colors.purpleAccent, size: 16),
                                    SizedBox(width: 4),
                                    Text('AI Insight',
                                        style: TextStyle(
                                            color: Colors.purpleAccent)),
                                  ],
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: widget.project.progress,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation(
                                AppTheme.primaryYellow),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              delegate: _SliverAppBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: AppTheme.primaryOrange,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppTheme.primaryOrange,
                  tabs: const [
                    Tab(text: 'Tasks'),
                    Tab(text: 'Materials'),
                    Tab(text: 'Reports'),
                    Tab(text: 'Team & Chat'),
                  ],
                ),
              ),
              pinned: true,
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildTasksTab(),
            _buildMaterialsTab(),
            _buildReportsTab(),
            _buildTeamTab(),
          ],
        ),
      ),
      // FAB only for specific actions allowed for Engineer
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final index = _tabController.index;
          if (index == 0) {
            // Add Task (If permitted, or maybe Request Task) - adhering to strict Engineer role, maybe "Create Task" if lead engineer
            // Assuming Engineer can create tasks for workers
            // Navigator.pushNamed(context, '/createTask', arguments: widget.project);
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Create Task')));
          } else if (index == 1) {
            Navigator.pushNamed(
                context, '/materialRequests'); // Logic to pre-fill project
          } else if (index == 2) {
            Navigator.pushNamed(context, '/engineerDailyReport');
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTasksTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5, // Mock
      itemBuilder: (context, index) {
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text('Project Task ${index + 1}'),
            subtitle: const Text('Status: In Progress'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // Navigation with PUSH
              Navigator.pushNamed(context, '/taskDetail',
                  arguments: {'id': index});
            },
          ),
        );
      },
    );
  }

  Widget _buildMaterialsTab() {
    return const Center(child: Text("Materials Usage & Requests"));
  }

  Widget _buildReportsTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.description_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text("Daily Reports"),
          TextButton(onPressed: () {}, child: const Text("View All"))
        ],
      ),
    );
  }

  Widget _buildTeamTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const ListTile(
          leading: CircleAvatar(child: Icon(Icons.chat)),
          title: Text('Project Group Chat'),
          subtitle: Text('Tap to open'),
          trailing: Icon(Icons.arrow_forward),
        ),
        const Divider(),
        const Padding(
          padding: EdgeInsets.all(8.0),
          child: Text('Assigned Workers',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        ListTile(
            leading: const CircleAvatar(child: Text('W')),
            title: const Text('Worker 1'),
            subtitle: const Text('Present'),
            trailing:
                IconButton(icon: const Icon(Icons.message), onPressed: () {})),
        ListTile(
            leading: const CircleAvatar(child: Text('W')),
            title: const Text('Worker 2'),
            subtitle: const Text('Absent'),
            trailing:
                IconButton(icon: const Icon(Icons.message), onPressed: () {})),
      ],
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
