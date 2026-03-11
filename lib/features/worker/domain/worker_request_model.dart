import 'package:hive/hive.dart';

part 'worker_request_model.g.dart';

@HiveType(typeId: 12)
class WorkerRequestModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String workerId;

  @HiveField(2)
  final String workerName;

  @HiveField(3)
  final String type; // Leave, Advance, Complaint

  @HiveField(4)
  final String description;

  @HiveField(5)
  final String status; // Pending, Approved, Rejected

  @HiveField(6)
  final DateTime createdAt;

  WorkerRequestModel({
    required this.id,
    required this.workerId,
    required this.workerName,
    required this.type,
    required this.description,
    required this.status,
    required this.createdAt,
  });

  WorkerRequestModel copyWith({
    String? id,
    String? workerId,
    String? workerName,
    String? type,
    String? description,
    String? status,
    DateTime? createdAt,
  }) {
    return WorkerRequestModel(
      id: id ?? this.id,
      workerId: workerId ?? this.workerId,
      workerName: workerName ?? this.workerName,
      type: type ?? this.type,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
