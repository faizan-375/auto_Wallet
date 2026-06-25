import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../models/message_model.dart';
import '../../../theme/auto_wallet_theme.dart';
import '../../../widgets/auto_wallet_brand.dart';

class ChatTab extends StatefulWidget {
  final String groupId;
  final String groupName;

  const ChatTab({super.key, required this.groupId, required this.groupName});

  @override
  State<ChatTab> createState() => _ChatTabState();
}

class _ChatTabState extends State<ChatTab> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _sendMessage() {
    if (_messageController.text.trim().isEmpty) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return;

    final message = MessageModel(
      messageId: '',
      senderId: user.userId,
      senderName: user.name,
      groupId: widget.groupId,
      text: _messageController.text.trim(),
      timestamp: DateTime.now(),
    );

    chatProvider.sendMessage(widget.groupId, message);
    _messageController.clear();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final chatProvider = Provider.of<ChatProvider>(context);

    return Column(
      children: [
        Expanded(
          child: StreamBuilder<List<MessageModel>>(
            stream: chatProvider.getMessages(widget.groupId),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final messages = snapshot.data!;

              if (messages.isEmpty) {
                return const AutoWalletEmptyState(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'No messages yet',
                  message: 'Start the group chat for bill notes and reminders.',
                );
              }

              return Semantics(
                label: 'messageList',
                child: ListView.builder(
                  reverse: true,
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe =
                        message.senderId == authProvider.currentUser?.userId;

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          gradient: isMe
                              ? AutoWalletTheme.primaryGradient
                              : null,
                          color: isMe ? null : Colors.white,
                          border: Border.all(
                            color: isMe
                                ? Colors.transparent
                                : AutoWalletTheme.border,
                          ),
                          boxShadow: isMe
                              ? AutoWalletTheme.softShadow(AutoWalletTheme.ink)
                              : null,
                          borderRadius: BorderRadius.circular(8).copyWith(
                            bottomRight: isMe
                                ? const Radius.circular(2)
                                : const Radius.circular(8),
                            bottomLeft: isMe
                                ? const Radius.circular(8)
                                : const Radius.circular(2),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: isMe
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            if (!isMe)
                              Text(
                                message.senderName,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                  color: AutoWalletTheme.teal,
                                ),
                              ),
                            Text(
                              message.text,
                              style: TextStyle(
                                color: isMe
                                    ? Colors.white
                                    : AutoWalletTheme.ink,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              DateFormat('h:mm a').format(message.timestamp),
                              style: TextStyle(
                                color: isMe
                                    ? Colors.white70
                                    : AutoWalletTheme.muted,
                                fontSize: 9,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: 'chatInputField',
                  textField: true,
                  child: TextField(
                    key: const ValueKey('chatInputField'),
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message',
                      prefixIcon: Icon(Icons.chat_bubble_outline_rounded),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                label: 'sendMessageButton',
                button: true,
                child: IconButton.filled(
                  key: const ValueKey('sendMessageButton'),
                  icon: const Icon(Icons.send_rounded),
                  onPressed: _sendMessage,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
