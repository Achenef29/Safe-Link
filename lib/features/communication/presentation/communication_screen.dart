import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../data/demo_conversations.dart';
import '../models/conversation.dart';
import '../models/message.dart';

class CommunicationScreen extends StatefulWidget {
  const CommunicationScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<CommunicationScreen> createState() => _CommunicationScreenState();
}

class _CommunicationScreenState extends State<CommunicationScreen> {
  static const Color teal = Color(0xFF087F8C);
  static const Color ink = Color(0xFF18343B);
  static const Color muted = Color(0xFF71858A);
  static const Color background = Color(0xFFF4F8F8);

  late List<Conversation> conversations;

  @override
  void initState() {
    super.initState();
    conversations = List.of(demoConversations);
  }

  List<Conversation> get visibleConversations {
    switch (widget.role.name) {
      case 'survivor':
        return conversations.where((item) => item.id == 'CON-001').toList();
      case 'serviceProvider':
        return conversations.where((item) => item.id == 'CON-002').toList();
      case 'caseWorker':
        return conversations
            .where((item) => item.id == 'CON-001' || item.id == 'CON-002')
            .toList();
      case 'administrator':
        return conversations;
      default:
        return [];
    }
  }

  bool get canSendMessages => widget.role.name != 'administrator';

  void updateConversation(Conversation updated) {
    setState(() {
      conversations = conversations.map((item) {
        return item.id == updated.id ? updated : item;
      }).toList();
    });
  }

  String formatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0 && date.day == now.day) {
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    }

    if (difference.inDays < 7) {
      const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return days[date.weekday - 1];
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final items = visibleConversations;
    final unread = items.fold<int>(
      0,
      (total, item) => total + item.unreadCount,
    );

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
        title: const Text(
          'Communication Center',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF087F8C), Color(0xFF20A6A0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.forum_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Text(
                        '${items.length} conversations',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  'Your conversations',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  unread == 0
                      ? 'You are all caught up.'
                      : '$unread unread ${unread == 1 ? 'message' : 'messages'}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E7),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFFF1DDB7)),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  color: Color(0xFF98651A),
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Demonstration only — messages are not delivered or stored securely. Do not enter real personal or sensitive information.',
                    style: TextStyle(
                      color: Color(0xFF79551F),
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent conversations',
                  style: TextStyle(
                    color: ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${items.length} available',
                style: const TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'No conversations are currently available for this role.',
                textAlign: TextAlign.center,
                style: TextStyle(color: muted),
              ),
            ),
          ...items.map(buildConversationCard),
          const SizedBox(height: 12),
          const Text(
            'Conversation access is limited by the selected demonstration role.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 11, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget buildConversationCard(Conversation conversation) {
    final lastMessage = conversation.messages.isEmpty
        ? 'No messages yet'
        : conversation.messages.last.text;

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE8EEEE)),
        boxShadow: [
          BoxShadow(
            color: ink.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () {
          final opened = conversation.copyWith(unreadCount: 0);
          updateConversation(opened);

          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ConversationDetailScreen(
                conversation: opened,
                canSendMessages: canSendMessages,
                onChanged: updateConversation,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F4F3),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.support_agent_rounded,
                  color: teal,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      conversation.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF52696E),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatTime(conversation.updatedAt),
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                  const SizedBox(height: 9),
                  if (conversation.unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: const BoxDecoration(
                        color: teal,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${conversation.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    )
                  else
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF9AABAE),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ConversationDetailScreen extends StatefulWidget {
  const ConversationDetailScreen({
    super.key,
    required this.conversation,
    required this.canSendMessages,
    required this.onChanged,
  });

  final Conversation conversation;
  final bool canSendMessages;
  final ValueChanged<Conversation> onChanged;

  @override
  State<ConversationDetailScreen> createState() =>
      _ConversationDetailScreenState();
}

class _ConversationDetailScreenState extends State<ConversationDetailScreen> {
  static const Color teal = Color(0xFF087F8C);
  static const Color ink = Color(0xFF18343B);
  static const Color background = Color(0xFFF4F8F8);

  late Conversation conversation;
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    conversation = widget.conversation;
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  String formatMessageTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  void sendMessage() {
    final text = messageController.text.trim();
    if (text.isEmpty || !widget.canSendMessages) return;

    final now = DateTime.now();
    final message = Message(
      id: 'MSG-${now.microsecondsSinceEpoch}',
      text: text,
      sentAt: now,
      isOutgoing: true,
    );

    setState(() {
      conversation = conversation.copyWith(
        messages: [...conversation.messages, message],
        updatedAt: now,
        unreadCount: 0,
      );
    });

    widget.onChanged(conversation);
    messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              conversation.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              conversation.subtitle,
              style: const TextStyle(color: Color(0xFF71858A), fontSize: 11),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: const Color(0xFFFFF6E7),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: const Text(
              'Demo conversation only. Messages are not actually delivered.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF79551F),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              itemCount: conversation.messages.length,
              itemBuilder: (context, index) {
                final message = conversation.messages[index];
                return buildMessageBubble(message);
              },
            ),
          ),
          if (widget.canSendMessages)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Color(0xFFE6EEEE)),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: messageController,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Write a demonstration message...',
                          hintStyle: const TextStyle(fontSize: 12),
                          filled: true,
                          fillColor: background,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(24),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Material(
                      color: teal,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: sendMessage,
                        child: const Padding(
                          padding: EdgeInsets.all(13),
                          child: Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: const Text(
                'Administrator view — messages are read-only.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF71858A),
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildMessageBubble(Message message) {
    final outgoing = message.isOutgoing;

    return Align(
      alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(14, 11, 14, 8),
        decoration: BoxDecoration(
          color: outgoing ? teal : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft: Radius.circular(outgoing ? 17 : 5),
            bottomRight: Radius.circular(outgoing ? 5 : 17),
          ),
          border: outgoing ? null : Border.all(color: const Color(0xFFE7EEEE)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(
                color: outgoing ? Colors.white : ink,
                fontSize: 13,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              formatMessageTime(message.sentAt),
              style: TextStyle(
                color: outgoing
                    ? Colors.white.withValues(alpha: 0.75)
                    : const Color(0xFF8A9A9E),
                fontSize: 9,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
