class Message {
  const Message({
    required this.id,
    required this.text,
    required this.sentAt,
    required this.isOutgoing,
  });

  final String id;
  final String text;
  final DateTime sentAt;
  final bool isOutgoing;
}
