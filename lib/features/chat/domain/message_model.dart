import 'package:hive/hive.dart';

part 'message_model.g.dart';

@HiveType(typeId: 7)
class MessageModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String senderId;

  @HiveField(2)
  final String receiverId;

  @HiveField(3)
  final String projectId;

  @HiveField(4)
  final String text;

  @HiveField(5)
  final DateTime timestamp;

  MessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.projectId,
    required this.text,
    required this.timestamp,
  });
}
