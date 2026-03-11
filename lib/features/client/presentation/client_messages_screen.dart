import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../chat/domain/message_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'widgets/message_bubble.dart';

class ClientMessagesScreen extends ConsumerStatefulWidget {
  final String? projectId;
  const ClientMessagesScreen({super.key, this.projectId});

  @override
  ConsumerState<ClientMessagesScreen> createState() =>
      _ClientMessagesScreenState();
}

class _ClientMessagesScreenState extends ConsumerState<ClientMessagesScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late Box<MessageModel> _messageBox;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String senderId) async {
    if (_controller.text.trim().isEmpty) return;

    final msg = MessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: senderId,
      receiverId: 'engineer_1', // Dummy check
      projectId: widget.projectId ?? '1', // Use actual project ID or dummy
      text: _controller.text.trim(),
      timestamp: DateTime.now(),
    );

    await _messageBox.add(msg);
    _controller.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 100,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Messages')),
      body: FutureBuilder(
        future: Hive.openBox<MessageModel>('messagesBox'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            // Fallback if box opening fails (e.g. mock mode)
            return const Center(child: Text('Chat unavailable offline'));
          }

          _messageBox = Hive.box<MessageModel>('messagesBox');

          final clientUser = ref.watch(authProvider).value;
          if (clientUser == null) {
            return const Center(child: Text("Please login"));
          }
          final String myId = clientUser.id.toString();

          return Column(
            children: [
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: _messageBox.listenable(),
                  builder: (context, Box<MessageModel> box, _) {
                    final messages = box.values
                        .where((m) =>
                            widget.projectId == null ||
                            m.projectId == widget.projectId)
                        .toList();

                    if (messages.isEmpty) {
                      return const Center(
                          child: Text('No messages yet. Start chatting!'));
                    }

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isMe = msg.senderId == myId;
                        return MessageBubble(
                          text: msg.text,
                          isMe: isMe,
                          timestamp: msg.timestamp,
                        );
                      },
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.white,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: InputDecoration(
                          hintText: 'Type a message...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () => _sendMessage(myId),
                      icon: const Icon(Icons.send),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
