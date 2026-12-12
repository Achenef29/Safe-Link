import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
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
    final theme = Theme.of(context);
    final items = visibleConversations;
    final unread = items.fold<int>(
      0,
      (total, item) => total + item.unreadCount,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Communication Center')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            PageHero(
              title: 'Your conversations',
              subtitle: unread == 0
                  ? 'You are all caught up.'
                  : '$unread unread ${unread == 1 ? 'message' : 'messages'}',
              icon: Icons.forum_rounded,
            ),
            const SizedBox(height: 16),
            const InfoBanner(
              icon: Icons.info_outline_rounded,
              tone: BannerTone.warning,
              message:
                  'Demonstration only. Messages are not delivered or stored '
                  'securely. Do not enter real personal or sensitive '
                  'information.',
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: SectionHeader('Recent conversations')),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${items.length} available',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (items.isEmpty)
              const EmptyState(
                icon: Icons.forum_outlined,
                title: 'No conversations',
                message:
                    'No conversations are currently available for this role.',
              )
            else
              ...items.map(buildConversationCard),
            const SizedBox(height: 8),
            Text(
              'Conversation access is limited by the selected demonstration role.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildConversationCard(Conversation conversation) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasUnread = conversation.unreadCount > 0;
    final lastMessage = conversation.messages.isEmpty
        ? 'No messages yet'
        : conversation.messages.last.text;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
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
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    Icons.support_agent_rounded,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        conversation.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        conversation.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        lastMessage,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: hasUnread
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                          fontWeight:
                              hasUnread ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatTime(conversation.updatedAt),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: hasUnread
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight:
                            hasUnread ? FontWeight.w800 : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (hasUnread)
                      Container(
                        constraints: const BoxConstraints(minWidth: 24),
                        height: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 7),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${conversation.unreadCount}',
                          style: TextStyle(
                            color: scheme.onPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      )
                    else
                      Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                  ],
                ),
              ],
            ),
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
  late Conversation conversation;
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    conversation = widget.conversation;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.jumpTo(scrollController.position.maxScrollExtent);
      }
    });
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

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dayLabel(DateTime date) {
    final now = DateTime.now();
    if (_sameDay(now, date)) return 'Today';
    if (_sameDay(now.subtract(const Duration(days: 1)), date)) {
      return 'Yesterday';
    }
    return '${date.day}/${date.month}/${date.year}';
  }

  /// Messages interleaved with a [DateTime] marker at the start of each day.
  List<Object> get _entries {
    final result = <Object>[];
    DateTime? last;
    for (final message in conversation.messages) {
      if (last == null || !_sameDay(last, message.sentAt)) {
        result.add(message.sentAt);
      }
      result.add(message);
      last = message.sentAt;
    }
    return result;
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final entries = _entries;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                Icons.support_agent_rounded,
                size: 20,
                color: scheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    conversation.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    conversation.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.amberSoft,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: const Text(
              'Demo conversation only. Messages are not actually delivered.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.amber,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                if (entry is DateTime) return _daySeparator(entry);
                return buildMessageBubble(entry as Message);
              },
            ),
          ),
          if (widget.canSendMessages)
            _composer()
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: scheme.surface,
              child: SafeArea(
                top: false,
                child: Text(
                  'Administrator view: messages are read-only.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _daySeparator(DateTime date) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14, top: 4),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            _dayLabel(date),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }

  Widget _composer() {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: messageController,
                  minLines: 1,
                  maxLines: 4,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Write a demonstration message',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: messageController,
                builder: (context, value, child) {
                  return IconButton.filled(
                    tooltip: 'Send message',
                    onPressed: value.text.trim().isEmpty ? null : sendMessage,
                    style: IconButton.styleFrom(
                      minimumSize: const Size(54, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.send_rounded),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildMessageBubble(Message message) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final outgoing = message.isOutgoing;
    final textColor = outgoing ? scheme.onPrimary : scheme.onSurface;

    return Align(
      alignment: outgoing ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          color: outgoing ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(outgoing ? 18 : 5),
            bottomRight: Radius.circular(outgoing ? 5 : 18),
          ),
          border: outgoing ? null : Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                message.text,
                style: TextStyle(color: textColor, fontSize: 15, height: 1.4),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              formatMessageTime(message.sentAt),
              style: TextStyle(
                color: textColor.withValues(alpha: 0.72),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
