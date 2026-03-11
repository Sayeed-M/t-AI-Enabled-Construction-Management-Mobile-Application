import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 2)
class TaskModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String status; // todo, inProgress, done

  @HiveField(4)
  final int projectId;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime updatedAt;

  @HiveField(7)
  final int? assigneeId;

  @HiveField(8)
  final DateTime? deadline;

  @HiveField(9)
  final List<String> materialsRequired;

  @HiveField(10)
  final List<String> toolsRequired;

  @HiveField(11)
  final List<String> assignedWorkerIds;

  @HiveField(12)
  final List<String> progressPhotos;

  @HiveField(13)
  final String? workerNotes;

  @HiveField(14)
  final int pointsReward;

  TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.projectId,
    required this.createdAt,
    required this.updatedAt,
    this.assigneeId,
    this.deadline,
    this.materialsRequired = const [],
    this.toolsRequired = const [],
    this.assignedWorkerIds = const [],
    this.progressPhotos = const [],
    this.workerNotes,
    this.pointsReward = 0,
  });

  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    String? status,
    int? projectId,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? assigneeId,
    DateTime? deadline,
    List<String>? materialsRequired,
    List<String>? toolsRequired,
    List<String>? assignedWorkerIds,
    List<String>? progressPhotos,
    String? workerNotes,
    int? pointsReward,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      projectId: projectId ?? this.projectId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      assigneeId: assigneeId ?? this.assigneeId,
      deadline: deadline ?? this.deadline,
      materialsRequired: materialsRequired ?? this.materialsRequired,
      toolsRequired: toolsRequired ?? this.toolsRequired,
      assignedWorkerIds: assignedWorkerIds ?? this.assignedWorkerIds,
      progressPhotos: progressPhotos ?? this.progressPhotos,
      workerNotes: workerNotes ?? this.workerNotes,
      pointsReward: pointsReward ?? this.pointsReward,
    );
  }
}
