import 'package:hive/hive.dart';

part 'worker_leave_model.g.dart';

@HiveType(typeId: 13)
class WorkerLeaveModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final int workerId;

  @HiveField(2)
  final String leaveType; // Full Day, Half Day, Sick, etc.

  @HiveField(3)
  final DateTime fromDate;

  @HiveField(4)
  final DateTime toDate;

  @HiveField(5)
  final String reason;

  @HiveField(6)
  final String status; // Pending, Approved, Rejected

  @HiveField(7)
  final String? rejectionReason;

  @HiveField(8)
  final String? documentUrl; // Optional photo proof

  @HiveField(9)
  final DateTime appliedAt;

  @HiveField(10)
  final String workerName;

  WorkerLeaveModel({
    required this.id,
    required this.workerId,
    required this.leaveType,
    required this.fromDate,
    required this.toDate,
    required this.reason,
    required this.status,
    this.rejectionReason,
    this.documentUrl,
    required this.appliedAt,
    required this.workerName,
  });
}
