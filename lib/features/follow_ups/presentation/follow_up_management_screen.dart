import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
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
  static const teal = Color(0xFF176B67);
  static const ink = Color(0xFF173A38);
  static const pale = Color(0xFFE5F1EF);

  late List<FollowUpAppointment> appointments;
  final searchController = TextEditingController();

  String selectedFilter = 'All';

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

  Future<void> addAppointment() async {
    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay selectedTime = const TimeOfDay(hour: 9, minute: 0);
    String supportType = 'General follow-up';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Schedule appointment'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Support category',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: supportType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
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
                    const SizedBox(height: 18),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_month, color: teal),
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
                      leading: const Icon(Icons.access_time, color: teal),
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
                    const Text(
                      'A synthetic appointment will be assigned to Team A '
                      'and linked to CASE-001.',
                      style: TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 12,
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
                  style: FilledButton.styleFrom(backgroundColor: teal),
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
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Update appointment status',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              ...AppointmentStatus.values.map((status) {
                return ListTile(
                  leading: Icon(
                    status == appointment.status
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    color: teal,
                  ),
                  title: Text(status.label),
                  onTap: () => Navigator.pop(context, status),
                );
              }),
              const SizedBox(height: 12),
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
      backgroundColor: const Color(0xFFF5F8F7),
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Follow-up management',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
              ),
            ),
            Text(
              'Appointments and support coordination',
              style: TextStyle(
                fontSize: 10,
                color: Colors.blueGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
      ),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: addAppointment,
              backgroundColor: teal,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Schedule'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 100),
        children: [
          _hero(),
          const SizedBox(height: 18),
          _statistics(),
          const SizedBox(height: 24),
          const Text(
            'Appointments and follow-ups',
            style: TextStyle(
              color: ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search appointments or case IDs',
              prefixIcon: const Icon(Icons.search, color: teal),
              suffixIcon: searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                'All',
                'Upcoming',
                'Overdue',
                'Completed',
                'Cancelled',
              ].map((filter) {
                final selected = selectedFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: selected,
                    selectedColor: pale,
                    labelStyle: TextStyle(
                      color: selected ? teal : Colors.blueGrey,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => setState(() {
                      selectedFilter = filter;
                    }),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),
          if (items.isEmpty) _emptyState() else ...items.map(_appointmentCard),
          const SizedBox(height: 20),
          _privacyNotice(),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF124F4C),
            Color(0xFF176B67),
            Color(0xFF31978B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: teal.withValues(alpha: 0.20),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            top: -15,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: 32,
            bottom: -40,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.15),
                  ),
                ),
                child: const Icon(
                  Icons.calendar_month_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Your support,\\nwell coordinated.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                widget.role == UserRole.survivor
                    ? 'View your demonstration follow-up schedule.'
                    : 'Coordinate scheduled support activities and follow-ups.',
                style: const TextStyle(
                  color: Color(0xFFE1F2EF),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.17),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 14,
                      color: Colors.white,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'DEMONSTRATION WORKSPACE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statistics() {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            'Upcoming',
            upcomingCount.toString(),
            Icons.upcoming_outlined,
            const Color(0xFF247B76),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _statCard(
            'Overdue',
            overdueCount.toString(),
            Icons.warning_amber_rounded,
            const Color(0xFFB7791F),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: _statCard(
            'Completed',
            completedCount.toString(),
            Icons.task_alt,
            const Color(0xFF39845B),
          ),
        ),
      ],
    );
  }

  Widget _statCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE9EFED)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173A38).withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 37,
            height: 37,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 13),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              height: 1,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
              color: ink,
            ),
          ),
          const SizedBox(height: 7),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.blueGrey,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _appointmentCard(FollowUpAppointment appointment) {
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

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: overdue ? const Color(0xFFE8C991) : const Color(0xFFE8EFED),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173A38).withValues(alpha: 0.035),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 65,
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 5,
                ),
                decoration: BoxDecoration(
                  color: overdue
                      ? const Color(0xFFFFF5E7)
                      : const Color(0xFFEAF4F2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    Text(
                      months[date.month - 1],
                      style: TextStyle(
                        color: overdue ? const Color(0xFF9A651C) : teal,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      date.day.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        color: ink,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      date.year.toString(),
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            appointment.supportType,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        _statusPill(appointment.status),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_rounded,
                          color: teal,
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          TimeOfDay.fromDateTime(date).format(context),
                          style: const TextStyle(
                            color: ink,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      appointment.id,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F9F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Wrap(
              spacing: 15,
              runSpacing: 9,
              children: [
                _metadata(Icons.folder_outlined, appointment.caseId),
                _metadata(Icons.groups_outlined, appointment.assignedTeam),
                _metadata(Icons.flag_outlined, appointment.priority.label),
              ],
            ),
          ),
          if (overdue) ...[
            const SizedBox(height: 11),
            const Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: Color(0xFFB7791F),
                ),
                SizedBox(width: 6),
                Text(
                  'Past scheduled date',
                  style: TextStyle(
                    color: Color(0xFF9A651C),
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
          if (canManage) ...[
            const SizedBox(height: 11),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: () => updateStatus(appointment),
                icon: const Icon(Icons.edit_calendar_outlined, size: 16),
                label: const Text('Update status'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: teal,
                  side: const BorderSide(color: Color(0xFFD5E7E3)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 9,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _metadata(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: Colors.blueGrey),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
        ),
      ],
    );
  }

  Widget _statusPill(AppointmentStatus status) {
    final color = switch (status) {
      AppointmentStatus.scheduled => const Color(0xFF3476A5),
      AppointmentStatus.confirmed => const Color(0xFF247B76),
      AppointmentStatus.completed => const Color(0xFF39845B),
      AppointmentStatus.rescheduled => const Color(0xFF9A6B24),
      AppointmentStatus.cancelled => const Color(0xFF9B5151),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(Icons.event_busy_outlined, size: 38, color: Colors.blueGrey),
          SizedBox(height: 12),
          Text(
            'No appointments found',
            style: TextStyle(fontWeight: FontWeight.w800, color: ink),
          ),
          SizedBox(height: 5),
          Text(
            'Try another filter or search term.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget _privacyNotice() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pale,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined, color: teal),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Demo data only. Appointment changes are stored in memory '
              'for this session and reset when the app restarts. '
              'No messages or notifications are sent.',
              style: TextStyle(
                color: ink,
                fontSize: 12,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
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
