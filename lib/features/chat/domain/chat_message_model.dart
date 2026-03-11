import 'package:hive/hive.dart';

part 'chat_message_model.g.dart';

@HiveType(typeId: 31)
class ChatMessageModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String senderId;

  @HiveField(2)
  final String receiverId; // Can be groupId or userId

  @HiveField(3)
  final String text;

  @HiveField(4)
  final String? fileUrl;

  @HiveField(5)
  final DateTime timestamp;

  @HiveField(6)
  final bool isSeen;

  @HiveField(7)
  final bool isGroup;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.timestamp,
    this.fileUrl,
    this.isSeen = false,
    this.isGroup = false,
  });
}
