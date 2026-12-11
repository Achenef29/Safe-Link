import 'message.dart';

class Conversation {
  const Conversation({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.messages,
    required this.updatedAt,
    this.unreadCount = 0,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<Message> messages;
  final DateTime updatedAt;
  final int unreadCount;

  Conversation copyWith({
    List<Message>? messages,
    DateTime? updatedAt,
    int? unreadCount,
  }) {
    return Conversation(
      id: id,
      title: title,
      subtitle: subtitle,
      messages: messages ?? this.messages,
      updatedAt: updatedAt ?? this.updatedAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
