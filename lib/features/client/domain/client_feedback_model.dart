import 'package:hive/hive.dart';

part 'client_feedback_model.g.dart';

@HiveType(typeId: 24)
class ClientFeedbackModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String projectId;

  @HiveField(2)
  final String clientId;

  @HiveField(3)
  final String message;

  @HiveField(4)
  final DateTime timestamp;

  @HiveField(5)
  final String status; // 'Pending', 'In Review', 'Resolved'

  ClientFeedbackModel({
    required this.id,
    required this.projectId,
    required this.clientId,
    required this.message,
    required this.timestamp,
    this.status = 'Pending',
  });
}
