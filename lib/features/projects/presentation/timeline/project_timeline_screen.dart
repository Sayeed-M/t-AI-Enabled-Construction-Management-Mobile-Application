import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'timeline_controller.dart';
import 'widgets/date_header.dart';
import 'widgets/timeline_bar.dart';
import 'widgets/project_name_tile.dart';

class ProjectTimelineScreen extends ConsumerStatefulWidget {
  const ProjectTimelineScreen({super.key});

  @override
  ConsumerState<ProjectTimelineScreen> createState() => _ProjectTimelineScreenState();
}

class _ProjectTimelineScreenState extends ConsumerState<ProjectTimelineScreen> {
  final ScrollController _verticalController1 = ScrollController();
  final ScrollController _verticalController2 = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Sync vertical scrolling
    _verticalController1.addListener(() {
      if (_verticalController1.offset != _verticalController2.offset) {
        _verticalController2.jumpTo(_verticalController1.offset);
      }
    });
    _verticalController2.addListener(() {
      if (_verticalController2.offset != _verticalController1.offset) {
        _verticalController1.jumpTo(_verticalController2.offset);
      }
    });
  }

  @override
  void dispose() {
    _verticalController1.dispose();
    _verticalController2.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projects = ref.watch(timelineProjectsProvider);
    final bounds = ref.watch(timelineBoundsProvider);
    final zoom = ref.watch(timelineZoomProvider);
    
    // Base day width * zoom
    final dayWidth = 50.0 * zoom; 
    
    // Total width of timeline
    final totalDays = bounds.maxDate.difference(bounds.minDate).inDays + 1;
    final timelineWidth = totalDays * dayWidth;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Timeline'),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: () {
               if(zoom > 0.5) ref.read(timelineZoomProvider.notifier).state -= 0.25;
            },
          ),
           IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: () {
               if(zoom < 2.0) ref.read(timelineZoomProvider.notifier).state += 0.25;
            },
          ),
        ],
      ),
      body: projects.isEmpty 
          ? const Center(child: Text('No projects with dates found.'))
          : Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // LEFT COLUMN: Fixed Project Names
                      SizedBox(
                        width: 150,
                        child: Column(
                          children: [
                            // Header spacer
                            Container(
                              height: 50, 
                              color: Colors.grey[50], 
                              alignment: Alignment.center,
                              child: const Text('Projects', style: TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            Expanded(
                              child: ListView.builder(
                                controller: _verticalController1,
                                itemCount: projects.length,
                                itemBuilder: (context, index) {
                                  final project = projects[index];
                                  return ProjectNameTile(
                                    name: project.title,
                                    progress: project.progress,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // VERTICAL DIVIDER
                      const VerticalDivider(width: 1),

                      // RIGHT COLUMN: Scrollable Timeline
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _horizontalController,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: timelineWidth,
                            child: Column(
                              children: [
                                // Date Header
                                DateHeader(
                                  minDate: bounds.minDate,
                                  maxDate: bounds.maxDate,
                                  dayWidth: dayWidth,
                                ),
                                // Timeline Rows
                                Expanded(
                                  child: ListView.builder(
                                    controller: _verticalController2,
                                    itemCount: projects.length,
                                    itemBuilder: (context, index) {
                                      final project = projects[index];
                                      return Container(
                                        height: 60, // Match ProjectNameTile height
                                        alignment: Alignment.centerLeft,
                                        decoration: BoxDecoration(
                                          border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                                        ),
                                        child: TimelineBar(
                                          startDate: project.startDate!,
                                          endDate: project.endDate!,
                                          minDate: bounds.minDate,
                                          dayWidth: dayWidth,
                                          progress: project.progress,
                                          color: Colors.primaries[index % Colors.primaries.length],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
