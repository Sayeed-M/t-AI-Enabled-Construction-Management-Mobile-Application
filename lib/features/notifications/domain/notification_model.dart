import 'package:hive/hive.dart';

part 'notification_model.g.dart';

@HiveType(typeId: 33)
class NotificationModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String body;

  @HiveField(3)
  final String type; // feature related

  @HiveField(4)
  final String targetRole; // 'admin', 'engineer', 'worker', 'client'

  @HiveField(5)
  final DateTime timestamp;

  @HiveField(6)
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.targetRole,
    required this.timestamp,
    this.isRead = false,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? body,
    String? type,
    String? targetRole,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      targetRole: targetRole ?? this.targetRole,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}
