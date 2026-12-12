import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/app_search_field.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/demo_appointments.dart';
import '../models/follow_up_appointment.dart';

class FollowUpManagementScreen extends StatefulWidget {
  const FollowUpManagementScreen({
    super.key,
    required this.role,
  });

  final UserRole role;

  @override
  State<FollowUpManagementScreen> createState() =>
      _FollowUpManagementScreenState();
}

class _FollowUpManagementScreenState extends State<FollowUpManagementScreen> {
  late List<FollowUpAppointment> appointments;
  final searchController = TextEditingController();

  String selectedFilter = 'All';

  static const filters = [
    'All',
    'Upcoming',
    'Overdue',
    'Completed',
    'Cancelled',
  ];

  @override
  void initState() {
    super.initState();
    appointments = List.of(demoAppointments);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  bool get canManage => widget.role == UserRole.caseWorker;

  List<FollowUpAppointment> get roleAppointments {
    switch (widget.role) {
      case UserRole.survivor:
        return appointments.where((a) => a.caseId == 'CASE-001').toList();
      case UserRole.serviceProvider:
        return appointments.where((a) => a.assignedTeam == 'Team A').toList();
      case UserRole.caseWorker:
      case UserRole.administrator:
        return appointments;
    }
  }

  List<FollowUpAppointment> get filteredAppointments {
    var result = roleAppointments;

    if (selectedFilter != 'All') {
      result = result.where((appointment) {
        switch (selectedFilter) {
          case 'Upcoming':
            return appointment.scheduledAt.isAfter(DateTime.now()) &&
                appointment.status != AppointmentStatus.completed &&
                appointment.status != AppointmentStatus.cancelled;
          case 'Overdue':
            return appointment.scheduledAt.isBefore(DateTime.now()) &&
                appointment.status != AppointmentStatus.completed &&
                appointment.status != AppointmentStatus.cancelled;
          case 'Completed':
            return appointment.status == AppointmentStatus.completed;
          case 'Cancelled':
            return appointment.status == AppointmentStatus.cancelled;
          default:
            return true;
        }
      }).toList();
    }

    final query = searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((appointment) {
        return appointment.id.toLowerCase().contains(query) ||
            appointment.caseId.toLowerCase().contains(query) ||
            appointment.supportType.toLowerCase().contains(query) ||
            appointment.assignedTeam.toLowerCase().contains(query);
      }).toList();
    }

    result.sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return result;
  }

  int get upcomingCount => roleAppointments
      .where((a) =>
          a.scheduledAt.isAfter(DateTime.now()) &&
          a.status != AppointmentStatus.completed &&
          a.status != AppointmentStatus.cancelled)
      .length;

  int get overdueCount => roleAppointments
      .where((a) =>
          a.scheduledAt.isBefore(DateTime.now()) &&
          a.status != AppointmentStatus.completed &&
          a.status != AppointmentStatus.cancelled)
      .length;

  int get completedCount => roleAppointments
      .where((a) => a.status == AppointmentStatus.completed)
      .length;

  Color statusColor(AppointmentStatus status) => switch (status) {
        AppointmentStatus.scheduled => StatusColors.info,
        AppointmentStatus.confirmed => Theme.of(context).colorScheme.primary,
        AppointmentStatus.completed => StatusColors.success,
        AppointmentStatus.rescheduled => StatusColors.warning,
        AppointmentStatus.cancelled => StatusColors.danger,
      };

  Future<void> addAppointment() async {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);
    String supportType = 'General follow-up';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;

            return AlertDialog(
              title: const Text('Schedule appointment'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    DropdownButtonFormField<String>(
                      initialValue: supportType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Support category',
                      ),
                      items: const [
                        'General follow-up',
                        'Health and wellbeing',
                        'Psychosocial support',
                        'Legal information',
                        'Shelter information',
                      ].map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() => supportType = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.calendar_month, color: scheme.primary),
                      title: const Text('Date'),
                      subtitle: Text(formatDate(selectedDate)),
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (date != null) {
                          setDialogState(() => selectedDate = date);
                        }
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.access_time, color: scheme.primary),
                      title: const Text('Time'),
                      subtitle: Text(selectedTime.format(context)),
                      onTap: () async {
                        final time = await showTimePicker(
                          context: context,
                          initialTime: selectedTime,
                        );
                        if (time != null) {
                          setDialogState(() => selectedTime = time);
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'A synthetic appointment will be assigned to Team A '
                      'and linked to CASE-001.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Schedule'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true || !mounted) return;

    final scheduledAt = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    setState(() {
      final nextNumber = appointments.length + 1;
      appointments.add(
        FollowUpAppointment(
          id: 'APT-${nextNumber.toString().padLeft(3, '0')}',
          caseId: 'CASE-001',
          supportType: supportType,
          scheduledAt: scheduledAt,
          assignedTeam: 'Team A',
          status: AppointmentStatus.scheduled,
          priority: AppointmentPriority.routine,
          description: 'Synthetic appointment created in this session.',
        ),
      );
      selectedFilter = 'All';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demonstration appointment scheduled locally.'),
      ),
    );
  }

  Future<void> updateStatus(FollowUpAppointment appointment) async {
    final selected = await showModalBottomSheet<AppointmentStatus>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Update appointment status',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ),
              ...AppointmentStatus.values.map((status) {
                return ListTile(
                  selected: status == appointment.status,
                  leading: Icon(
                    status == appointment.status
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  title: Text(status.label),
                  onTap: () => Navigator.pop(sheetContext, status),
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (selected == null || !mounted) return;

    setState(() {
      final index = appointments.indexWhere((a) => a.id == appointment.id);
      if (index != -1) {
        appointments[index] = appointments[index].copyWith(status: selected);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = filteredAppointments;

    return Scaffold(
      appBar: AppBar(title: const Text('Follow-up management')),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: addAppointment,
              icon: const Icon(Icons.add),
              label: const Text('Schedule'),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            PageHero(
              title: widget.role == UserRole.survivor
                  ? 'Your appointments'
                  : 'Follow-up schedule',
              subtitle: widget.role == UserRole.survivor
                  ? 'View your demonstration follow-up schedule.'
                  : 'Coordinate scheduled support activities and follow-ups.',
              icon: Icons.calendar_month_rounded,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.upcoming_outlined,
                    label: 'Upcoming',
                    value: '$upcomingCount',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    icon: Icons.warning_amber_rounded,
                    label: 'Overdue',
                    value: '$overdueCount',
                    color: StatusColors.warning,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    icon: Icons.task_alt,
                    label: 'Completed',
                    value: '$completedCount',
                    color: StatusColors.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SectionHeader('Appointments and follow-ups'),
            AppSearchField(
              controller: searchController,
              hint: 'Search appointments or case IDs',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ChipFilterBar(
              options: filters,
              selected: selectedFilter,
              onSelected: (value) => setState(() => selectedFilter = value),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const EmptyState(
                icon: Icons.event_busy_outlined,
                title: 'No appointments found',
                message: 'Try another filter or search term.',
              )
            else
              ...items.map(_appointmentCard),
            const SizedBox(height: 8),
            const InfoBanner(
              icon: Icons.shield_outlined,
              message: 'Demo data only. Appointment changes are stored in '
                  'memory for this session and reset when the app restarts. '
                  'No messages or notifications are sent.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _appointmentCard(FollowUpAppointment appointment) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final overdue = appointment.scheduledAt.isBefore(DateTime.now()) &&
        appointment.status != AppointmentStatus.completed &&
        appointment.status != AppointmentStatus.cancelled;

    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];

    final date = appointment.scheduledAt;
    final accent = overdue ? StatusColors.warning : scheme.primary;
    final priorityColor = switch (appointment.priority) {
      AppointmentPriority.urgent => StatusColors.danger,
      AppointmentPriority.elevated => StatusColors.warning,
      AppointmentPriority.routine => scheme.onSurfaceVariant,
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: overdue
                ? StatusColors.warning.withValues(alpha: 0.5)
                : scheme.outlineVariant,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          months[date.month - 1],
                          style: TextStyle(
                            color: accent,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          date.day.toString().padLeft(2, '0'),
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          date.year.toString(),
                          style: TextStyle(
                            color: scheme.onSurfaceVariant,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment.supportType,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        StatusPill(
                          label: appointment.status.label,
                          color: statusColor(appointment.status),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Icon(Icons.access_time_rounded,
                                size: 18, color: scheme.primary),
                            const SizedBox(width: 6),
                            Text(
                              TimeOfDay.fromDateTime(date).format(context),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                appointment.id,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    _metadata(Icons.folder_outlined, appointment.caseId),
                    _metadata(Icons.groups_outlined, appointment.assignedTeam),
                    _metadata(
                      Icons.flag_outlined,
                      appointment.priority.label,
                      color: priorityColor,
                    ),
                  ],
                ),
              ),
              if (overdue) ...[
                const SizedBox(height: 12),
                const Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: StatusColors.warning,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Past scheduled date',
                      style: TextStyle(
                        color: StatusColors.warning,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
              if (canManage) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => updateStatus(appointment),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.edit_calendar_outlined, size: 18),
                  label: const Text('Update status'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _metadata(IconData icon, String label, {Color? color}) {
    final tint = color ?? Theme.of(context).colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: tint),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: tint,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
