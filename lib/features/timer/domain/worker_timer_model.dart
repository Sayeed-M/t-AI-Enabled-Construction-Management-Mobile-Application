import 'package:hive/hive.dart';

part 'worker_timer_model.g.dart';

@HiveType(typeId: 18)
class WorkerTimerModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int workerId;

  @HiveField(2)
  final int projectId;

  @HiveField(3)
  final DateTime startTime;

  @HiveField(4)
  final DateTime? endTime;

  @HiveField(5)
  final int durationSeconds; // Running total

  @HiveField(6)
  final bool isRunning;

  @HiveField(7)
  final DateTime lastUpdated; // For calculating diff when app closed

  WorkerTimerModel({
    required this.id,
    required this.workerId,
    required this.projectId,
    required this.startTime,
    this.endTime,
    this.durationSeconds = 0,
    this.isRunning = false,
    required this.lastUpdated,
  });

  WorkerTimerModel copyWith({
    String? id,
    int? workerId,
    int? projectId,
    DateTime? startTime,
    DateTime? endTime,
    int? durationSeconds,
    bool? isRunning,
    DateTime? lastUpdated,
  }) {
    return WorkerTimerModel(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      projectId: projectId ?? this.projectId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      isRunning: isRunning ?? this.isRunning,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
