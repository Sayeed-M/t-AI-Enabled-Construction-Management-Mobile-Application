import 'package:hive/hive.dart';

part 'tool_request_model.g.dart';

@HiveType(typeId: 10)
class ToolRequestModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String toolName;

  @HiveField(2)
  final String workerId;

  @HiveField(3)
  final String workerName;

  @HiveField(4)
  final String reason;

  @HiveField(5)
  final String status; // pending, approved, rejected, returned

  @HiveField(6)
  final DateTime requestedAt;

  @HiveField(7)
  final DateTime? returnDate;

  @HiveField(8)
  final String? toolId; // Link to ToolModel in inventory

  @HiveField(9)
  final int? projectId;

  ToolRequestModel({
    required this.id,
    required this.toolName,
    required this.workerId,
    required this.workerName,
    required this.reason,
    required this.status,
    required this.requestedAt,
    this.toolId,
    this.returnDate,
    this.projectId,
  });

  ToolRequestModel copyWith({
    String? id,
    String? toolName,
    String? workerId,
    String? workerName,
    String? reason,
    String? status,
    DateTime? requestedAt,
    DateTime? returnDate,
    String? toolId,
    int? projectId,
  }) {
    return ToolRequestModel(
      id: id ?? this.id,
      toolName: toolName ?? this.toolName,
      workerId: workerId ?? this.workerId,
      workerName: workerName ?? this.workerName,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      returnDate: returnDate ?? this.returnDate,
      toolId: toolId ?? this.toolId,
      projectId: projectId ?? this.projectId,
    );
  }
}
