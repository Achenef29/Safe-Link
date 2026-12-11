import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../data/demo_notifications.dart';
import '../models/notification_item.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({
    super.key,
    required this.role,
  });

  final UserRole role;

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  static const teal = Color(0xFF176B67);
  static const ink = Color(0xFF173A38);
  static const pale = Color(0xFFE5F1EF);

  late List<NotificationItem> notifications;

  String selectedFilter = 'All';
  bool discreetPreviews = true;
  bool appointmentAlerts = true;
  bool referralAlerts = true;
  bool activityAlerts = true;

  final filters = const [
    'All',
    'Unread',
    'Appointment',
    'Referral',
    'Case activity',
    'System',
  ];

  @override
  void initState() {
    super.initState();
    notifications = List.of(demoNotifications);
  }

  int get unreadCount => notifications.where((item) => !item.isRead).length;

  List<NotificationItem> get visibleNotifications {
    var result = notifications.where((item) {
      switch (item.type) {
        case NotificationType.appointment:
          return appointmentAlerts;
        case NotificationType.referral:
          return referralAlerts;
        case NotificationType.caseActivity:
          return activityAlerts;
        case NotificationType.system:
          return true;
      }
    }).toList();

    if (selectedFilter == 'Unread') {
      result = result.where((item) => !item.isRead).toList();
    } else if (selectedFilter != 'All') {
      result =
          result.where((item) => item.type.label == selectedFilter).toList();
    }

    result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return result;
  }

  IconData iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.appointment:
        return Icons.calendar_month_rounded;
      case NotificationType.referral:
        return Icons.route_rounded;
      case NotificationType.caseActivity:
        return Icons.folder_shared_outlined;
      case NotificationType.system:
        return Icons.shield_outlined;
    }
  }

  String formattedDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1 && !difference.isNegative) {
      return 'Just now';
    }
    if (difference.inHours < 24 && !difference.isNegative) {
      return '${difference.inHours}h ago';
    }
    if (difference.inDays < 7 && !difference.isNegative) {
      return '${difference.inDays}d ago';
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  void markAsRead(String id) {
    setState(() {
      notifications = notifications.map((item) {
        return item.id == id ? item.copyWith(isRead: true) : item;
      }).toList();
    });
  }

  void markAllAsRead() {
    setState(() {
      notifications =
          notifications.map((item) => item.copyWith(isRead: true)).toList();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications marked as read.')),
    );
  }

  void openPrivacySettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.of(context).viewInsets.bottom + 28,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Notification preferences',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choose what appears in this demonstration workspace.',
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: teal,
                    title: const Text(
                      'Discreet previews',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Use general wording instead of detailed messages.',
                    ),
                    value: discreetPreviews,
                    onChanged: (value) {
                      setState(() => discreetPreviews = value);
                      setSheetState(() {});
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: teal,
                    title: const Text('Appointment reminders'),
                    value: appointmentAlerts,
                    onChanged: (value) {
                      setState(() => appointmentAlerts = value);
                      setSheetState(() {});
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: teal,
                    title: const Text('Referral updates'),
                    value: referralAlerts,
                    onChanged: (value) {
                      setState(() => referralAlerts = value);
                      setSheetState(() {});
                    },
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeThumbColor: teal,
                    title: const Text('Case activity updates'),
                    value: activityAlerts,
                    onChanged: (value) {
                      setState(() => activityAlerts = value);
                      setSheetState(() {});
                    },
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'These preferences only affect this local demonstration. '
                    'They do not control device notifications.',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: teal,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () => Navigator.pop(sheetContext),
                      child: const Text('Save preferences'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget buildHero() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF176B67), Color(0xFF25958A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Your notifications',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.notifications_active_outlined,
                  color: Colors.white,
                  size: 27,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            unreadCount == 0
                ? 'You are all caught up.'
                : 'You have $unreadCount unread notifications.',
            style: const TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _heroStat('Total', notifications.length.toString()),
              const SizedBox(width: 28),
              _heroStat('Unread', unreadCount.toString()),
              const Spacer(),
              TextButton(
                onPressed: unreadCount == 0 ? null : markAllAsRead,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                ),
                child: const Text('Mark all read'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget buildNotificationCard(NotificationItem item) {
    final unread = !item.isRead;

    final displayMessage = discreetPreviews
        ? 'You have a new update. Open SAFE-LINK to view it.'
        : item.message;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: unread ? const Color(0xFFF0F7F6) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: BorderSide(
          color: unread ? const Color(0xFFBBD8D4) : const Color(0xFFE7ECEB),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => markAsRead(item.id),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: pale,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(iconFor(item.type), color: teal),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight:
                                  unread ? FontWeight.w800 : FontWeight.w600,
                              color: ink,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        if (unread)
                          Container(
                            width: 9,
                            height: 9,
                            decoration: const BoxDecoration(
                              color: teal,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      displayMessage,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Text(
                          item.type.label,
                          style: const TextStyle(
                            color: teal,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          formattedDate(item.createdAt),
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 11,
                          ),
                        ),
                        const Spacer(),
                        if (unread)
                          TextButton(
                            onPressed: () => markAsRead(item.id),
                            style: TextButton.styleFrom(
                              foregroundColor: teal,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(0, 30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Mark read',
                              style: TextStyle(fontSize: 11),
                            ),
                          )
                        else
                          const Icon(
                            Icons.check_circle_outline,
                            color: Colors.blueGrey,
                            size: 16,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final selected = selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              selectedColor: pale,
              backgroundColor: Colors.white,
              side: BorderSide(
                color: selected ? teal : const Color(0xFFE1E8E7),
              ),
              labelStyle: TextStyle(
                color: selected ? teal : Colors.blueGrey,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
              onSelected: (_) {
                setState(() => selectedFilter = filter);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = visibleNotifications;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F8),
      appBar: AppBar(
        title: const Text(
          'Notification Center',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Notification preferences',
            onPressed: openPrivacySettings,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          buildHero(),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: pale,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.lock_outline_rounded, color: teal),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Privacy matters. Notifications use discreet wording '
                    'to avoid exposing sensitive information.',
                    style: TextStyle(
                      color: ink,
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent activity',
                  style: TextStyle(
                    color: ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${items.length} items',
                style: const TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          buildFilters(),
          const SizedBox(height: 17),
          if (items.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: teal,
                    size: 42,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No notifications found',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    'Try another filter or review your preferences.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.blueGrey),
                  ),
                ],
              ),
            )
          else
            ...items.map(buildNotificationCard),
          const SizedBox(height: 18),
          const Center(
            child: Text(
              'SAFE-LINK demonstration environment',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
