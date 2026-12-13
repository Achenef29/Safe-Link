import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/settings/app_settings.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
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
  late List<NotificationItem> notifications;

  String selectedFilter = 'All';
  bool discreetPreviews = AppSettings.instance.discreetNotifications;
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
            final theme = Theme.of(context);

            return SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  4,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notification preferences',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Choose what appears in this demonstration workspace.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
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
                        AppSettings.instance.discreetNotifications = value;
                        setSheetState(() {});
                      },
                    ),
                    const Divider(),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Appointment reminders'),
                      value: appointmentAlerts,
                      onChanged: (value) {
                        setState(() => appointmentAlerts = value);
                        setSheetState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Referral updates'),
                      value: referralAlerts,
                      onChanged: (value) {
                        setState(() => referralAlerts = value);
                        setSheetState(() {});
                      },
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Case activity updates'),
                      value: activityAlerts,
                      onChanged: (value) {
                        setState(() => activityAlerts = value);
                        setSheetState(() {});
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'These preferences only affect this local demonstration. '
                      'They do not control device notifications.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: const Text('Save preferences'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildNotificationCard(NotificationItem item) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final unread = !item.isRead;

    final displayMessage = discreetPreviews
        ? 'You have a new update. Open SAFE-LINK to view it.'
        : item.message;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        color: unread
            ? scheme.primaryContainer.withValues(alpha: 0.55)
            : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: unread
                ? scheme.primary.withValues(alpha: 0.35)
                : scheme.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: () => markAsRead(item.id),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: unread ? scheme.primary : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    iconFor(item.type),
                    color: unread ? scheme.onPrimary : scheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight:
                                    unread ? FontWeight.w800 : FontWeight.w600,
                              ),
                            ),
                          ),
                          if (unread)
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: scheme.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        displayMessage,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Text(
                            item.type.label,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            formattedDate(item.createdAt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          if (unread)
                            TextButton(
                              onPressed: () => markAsRead(item.id),
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8),
                                minimumSize: const Size(0, 36),
                                tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Mark read'),
                            )
                          else
                            Icon(
                              Icons.check_circle_outline,
                              color: scheme.onSurfaceVariant,
                              size: 18,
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = visibleNotifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Center'),
        actions: [
          IconButton(
            tooltip: 'Notification preferences',
            onPressed: openPrivacySettings,
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            PageHero(
              title: 'Your notifications',
              subtitle: unreadCount == 0
                  ? 'You are all caught up.'
                  : 'You have $unreadCount unread '
                      '${unreadCount == 1 ? 'notification' : 'notifications'}.',
              icon: Icons.notifications_active_outlined,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.notifications_none_rounded,
                    label: 'Total',
                    value: '${notifications.length}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    icon: Icons.mark_email_unread_outlined,
                    label: 'Unread',
                    value: '$unreadCount',
                  ),
                ),
              ],
            ),
            if (unreadCount > 0) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: markAllAsRead,
                icon: const Icon(Icons.done_all_rounded),
                label: const Text('Mark all as read'),
              ),
            ],
            const SizedBox(height: 16),
            const InfoBanner(
              icon: Icons.lock_outline_rounded,
              message: 'Privacy matters. Notifications use discreet wording '
                  'to avoid exposing sensitive information.',
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                const Expanded(child: SectionHeader('Recent activity')),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${items.length} items',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            ChipFilterBar(
              options: filters,
              selected: selectedFilter,
              onSelected: (value) => setState(() => selectedFilter = value),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const EmptyState(
                icon: Icons.notifications_none_rounded,
                title: 'No notifications found',
                message: 'Try another filter or review your preferences.',
              )
            else
              ...items.map(buildNotificationCard),
            const SizedBox(height: 12),
            Center(
              child: Text(
                'SAFE-LINK demonstration environment',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
