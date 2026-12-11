import '../models/conversation.dart';
import '../models/message.dart';

final List<Conversation> demoConversations = [
  Conversation(
    id: 'CON-001',
    title: 'Support coordination',
    subtitle: 'Case Worker',
    updatedAt: DateTime(2026, 12, 11, 9, 15),
    unreadCount: 2,
    messages: [
      Message(
        id: 'MSG-001',
        text: 'Hello. This is a demonstration support conversation.',
        sentAt: DateTime(2026, 12, 11, 8, 45),
        isOutgoing: false,
      ),
      Message(
        id: 'MSG-002',
        text: 'Thank you. I will review the available information.',
        sentAt: DateTime(2026, 12, 11, 9, 0),
        isOutgoing: true,
      ),
      Message(
        id: 'MSG-003',
        text: 'Please let us know if you need further assistance.',
        sentAt: DateTime(2026, 12, 11, 9, 15),
        isOutgoing: false,
      ),
    ],
  ),
  Conversation(
    id: 'CON-002',
    title: 'Service coordination',
    subtitle: 'Service Provider',
    updatedAt: DateTime(2026, 12, 10, 14, 20),
    unreadCount: 1,
    messages: [
      Message(
        id: 'MSG-004',
        text: 'A demonstration referral update is available.',
        sentAt: DateTime(2026, 12, 10, 14, 10),
        isOutgoing: false,
      ),
      Message(
        id: 'MSG-005',
        text: 'Thank you for the update.',
        sentAt: DateTime(2026, 12, 10, 14, 20),
        isOutgoing: true,
      ),
    ],
  ),
  Conversation(
    id: 'CON-003',
    title: 'Platform assistance',
    subtitle: 'SAFE-LINK Support',
    updatedAt: DateTime(2026, 12, 9, 11, 30),
    unreadCount: 0,
    messages: [
      Message(
        id: 'MSG-006',
        text: 'Welcome to the SAFE-LINK demonstration workspace.',
        sentAt: DateTime(2026, 12, 9, 11, 30),
        isOutgoing: false,
      ),
    ],
  ),
];
