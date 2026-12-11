enum NotificationType {
  appointment,
  referral,
  caseActivity,
  system,
}

extension NotificationTypeLabel on NotificationType {
  String get label => switch (this) {
        NotificationType.appointment => 'Appointment',
        NotificationType.referral => 'Referral',
        NotificationType.caseActivity => 'Case activity',
        NotificationType.system => 'System',
      };
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.isDiscreet = true,
  });

  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final bool isDiscreet;

  NotificationItem copyWith({
    bool? isRead,
    bool? isDiscreet,
  }) {
    return NotificationItem(
      id: id,
      title: title,
      message: message,
      type: type,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      isDiscreet: isDiscreet ?? this.isDiscreet,
    );
  }
}
