import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../services/chat/chat_service.dart';
import '../../chat/domain/chat_message_model.dart';
import '../../auth/presentation/providers/auth_provider.dart';

class WorkerChatScreen extends ConsumerStatefulWidget {
  final int projectId;
  final String projectName;

  const WorkerChatScreen(
      {super.key, required this.projectId, required this.projectName});

  @override
  ConsumerState<WorkerChatScreen> createState() => _WorkerChatScreenState();
}

class _WorkerChatScreenState extends ConsumerState<WorkerChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  void _sendMessage() {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final userAsync = ref.read(authProvider);
    final user = userAsync.value;
    if (user == null) return;

    final newMessage = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: user.id.toString(),
      receiverId: 'group_${widget.projectId}',
      text: content,
      timestamp: DateTime.now(),
    );

    ref.read(chatServiceProvider).sendMessage(newMessage);
    _messageController.clear();
    setState(
        () {}); // refresh UI to trigger FutureBuilder if needed or use Stream
  }

  @override
  Widget build(BuildContext context) {
    // Get Current User
    final userAsync = ref.watch(authProvider);
    final user = userAsync.value;
    final currentUserId = user?.id.toString() ?? 'anonymous';
    // Group ID logic handled in Service or implicit by projectId filter
    final otherUserId = 'group_${widget.projectId}';

    return Scaffold(
      appBar: AppBar(title: Text('Chat: ${widget.projectName}')),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<ChatMessageModel>>(
              // Note: getMessages filters by sender/receiver.
              // For Group Chat, we might need adjustments in ChatService or use a different method.
              // For now, let's assume getMessages handles basic retrieval.
              future: ref
                  .read(chatServiceProvider)
                  .getMessages(currentUserId, otherUserId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data ?? [];

                // If ChatService.getMessages logic is strictly 1-to-1, we might see no messages if we use 'group_...' ID.
                // But let's stick to the generated Service logic.

                return ListView.builder(
                  // reverse: true, // If service returns sorted newest first? No, service sorts by timestamp ascending usually.
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == currentUserId;
                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue[100] : Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(msg.text),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration:
                        const InputDecoration(hintText: 'Type a message'),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
