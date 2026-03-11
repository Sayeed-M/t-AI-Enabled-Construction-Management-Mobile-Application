import 'package:hive/hive.dart';
import 'milestone_model.dart';

part 'project_model.g.dart';

@HiveType(typeId: 1)
class ProjectModel {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final double progress;

  @HiveField(4)
  final List<int> taskIds;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime updatedAt;

  @HiveField(7)
  final DateTime? startDate;

  @HiveField(8)
  final DateTime? endDate;

  @HiveField(9)
  final String status;

  @HiveField(10)
  final String location;

  @HiveField(11)
  final int? clientId;

  @HiveField(12)
  final List<MilestoneModel> milestones;

  @HiveField(13)
  final List<String> documents;

  @HiveField(14)
  final List<int> assignedEngineerIds;

  @HiveField(15)
  final double budget;

  @HiveField(16)
  final double budgetUsed;

  @HiveField(17)
  final double latitude;

  @HiveField(18)
  final double longitude;

  @HiveField(19)
  final DateTime? estimatedCompletion;

  @HiveField(20)
  final List<String> materialsUsed;

  @HiveField(21)
  final List<String> photos;

  String get name => title;

  ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    required this.progress,
    required this.taskIds,
    required this.createdAt,
    required this.updatedAt,
    this.startDate,
    this.endDate,
    this.status = 'active',
    this.location = 'Unknown',
    this.clientId,
    this.milestones = const [],
    this.documents = const [],
    this.assignedEngineerIds = const [],
    required this.budget, // Make required, or default to 0.0 in constructor body if preferred, but existing code had default. Let's keep consistency.
    this.budgetUsed = 0.0,
    this.latitude = 0.0,
    this.longitude = 0.0,
    this.estimatedCompletion,
    this.materialsUsed = const [],
    this.photos = const [],
  });

  ProjectModel copyWith({
    int? id,
    String? title,
    String? description,
    double? progress,
    List<int>? taskIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? startDate,
    DateTime? endDate,
    String? status,
    String? location,
    int? clientId,
    List<MilestoneModel>? milestones,
    List<String>? documents,
    List<int>? assignedEngineerIds,
    double? budget,
    double? budgetUsed,
    double? latitude,
    double? longitude,
    DateTime? estimatedCompletion,
    List<String>? materialsUsed,
    List<String>? photos,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      progress: progress ?? this.progress,
      taskIds: taskIds ?? this.taskIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      location: location ?? this.location,
      clientId: clientId ?? this.clientId,
      milestones: milestones ?? this.milestones,
      documents: documents ?? this.documents,
      assignedEngineerIds: assignedEngineerIds ?? this.assignedEngineerIds,
      budget: budget ?? this.budget,
      budgetUsed: budgetUsed ?? this.budgetUsed,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      estimatedCompletion: estimatedCompletion ?? this.estimatedCompletion,
      materialsUsed: materialsUsed ?? this.materialsUsed,
      photos: photos ?? this.photos,
    );
  }
}
