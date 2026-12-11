import '../models/notification_item.dart';

final List<NotificationItem> demoNotifications = [
  NotificationItem(
    id: 'NOT-001',
    title: 'Upcoming appointment',
    message: 'A demonstration support appointment is scheduled soon.',
    type: NotificationType.appointment,
    createdAt: DateTime(2026, 12, 11, 9, 0),
  ),
  NotificationItem(
    id: 'NOT-002',
    title: 'Referral status updated',
    message: 'A demonstration referral has received a status update.',
    type: NotificationType.referral,
    createdAt: DateTime(2026, 12, 10, 14, 30),
  ),
  NotificationItem(
    id: 'NOT-003',
    title: 'Support activity updated',
    message: 'A demonstration support record has been updated.',
    type: NotificationType.caseActivity,
    createdAt: DateTime(2026, 12, 10, 10, 15),
    isRead: true,
  ),
  NotificationItem(
    id: 'NOT-004',
    title: 'Privacy reminder',
    message: 'Review your notification privacy preferences.',
    type: NotificationType.system,
    createdAt: DateTime(2026, 12, 9, 11, 0),
  ),
  NotificationItem(
    id: 'NOT-005',
    title: 'Follow-up reminder',
    message: 'There is a demonstration follow-up in your schedule.',
    type: NotificationType.appointment,
    createdAt: DateTime(2026, 12, 8, 8, 30),
    isRead: true,
  ),
];
