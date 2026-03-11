import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/chat/domain/chat_message_model.dart';

final chatServiceProvider = Provider<ChatService>((ref) {
  return ChatService();
});

class ChatService {
  static const String _boxName = 'chatBox';

  Future<Box<ChatMessageModel>> get _box async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<ChatMessageModel>(_boxName);
    } else {
      return await Hive.openBox<ChatMessageModel>(_boxName);
    }
  }

  Future<void> sendMessage(ChatMessageModel message) async {
    final box = await _box;
    await box.add(message);
  }

  Future<List<ChatMessageModel>> getMessages(
      String currentUserId, String otherUserId) async {
    final box = await _box;
    final all = box.values.toList();
    // Simple filter for 1-to-1 chat
    return all
        .where((msg) =>
            (msg.senderId == currentUserId && msg.receiverId == otherUserId) ||
            (msg.senderId == otherUserId && msg.receiverId == currentUserId))
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }
}
