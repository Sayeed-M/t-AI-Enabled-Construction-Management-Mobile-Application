import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/project_model.dart';
import '../project_controller.dart';

// ZOOM STATE
final timelineZoomProvider = StateProvider<double>((ref) => 1.0);

// FILTERED PROJECTS (Ensure they have start/end dates)
final timelineProjectsProvider = Provider<List<ProjectModel>>((ref) {
  final projectsAsync = ref.watch(projectListProvider);
  return projectsAsync.when(
    data: (projects) => projects.where((p) => p.startDate != null && p.endDate != null).toList(),
    loading: () => [],
    error: (_, __) => [],
  );
});

// Calculate MIN Start Date and MAX End Date for the whole timeline
final timelineBoundsProvider = Provider<({DateTime minDate, DateTime maxDate})>((ref) {
  final projects = ref.watch(timelineProjectsProvider);
  if (projects.isEmpty) {
    final now = DateTime.now();
    return (minDate: now.subtract(const Duration(days: 30)), maxDate: now.add(const Duration(days: 30)));
  }

  DateTime min = projects.first.startDate!;
  DateTime max = projects.first.endDate!;

  for (var p in projects) {
    if (p.startDate!.isBefore(min)) min = p.startDate!;
    if (p.endDate!.isAfter(max)) max = p.endDate!;
  }

  // Add some buffer
  return (
    minDate: min.subtract(const Duration(days: 7)), 
    maxDate: max.add(const Duration(days: 7))
  );
});
