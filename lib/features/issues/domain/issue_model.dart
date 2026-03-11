import 'package:hive/hive.dart';

part 'issue_model.g.dart';

@HiveType(typeId: 4)
class IssueModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String status; // open, resolved

  @HiveField(4)
  final String priority; // high, medium, low

  @HiveField(5)
  final List<String> imagePaths;

  @HiveField(6)
  final DateTime createdAt;

  @HiveField(7)
  final String reporterId;

  @HiveField(8)
  final int projectId;

  @HiveField(9)
  final String location;

  IssueModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.imagePaths,
    required this.createdAt,
    required this.reporterId,
    required this.projectId,
    this.location = '',
  });

  IssueModel copyWith({
    String? id,
    String? title,
    String? description,
    String? status,
    String? priority,
    List<String>? imagePaths,
    DateTime? createdAt,
    String? reporterId,
    int? projectId,
    String? location,
  }) {
    return IssueModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      imagePaths: imagePaths ?? this.imagePaths,
      createdAt: createdAt ?? this.createdAt,
      reporterId: reporterId ?? this.reporterId,
      projectId: projectId ?? this.projectId,
      location: location ?? this.location,
    );
  }
}
