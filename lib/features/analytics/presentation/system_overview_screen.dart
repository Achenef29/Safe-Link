import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../user_management/data/user_repository.dart';
import '../../services/data/service_repository.dart';
import '../../services/models/service_record.dart';
import '../../support_requests/data/support_request_repository.dart';
import '../../support_requests/models/support_request.dart';
import '../../case_management/data/demo_cases.dart';
import '../../case_management/models/case_record.dart';
import '../../follow_ups/data/demo_appointments.dart';
import '../../follow_ups/models/follow_up_appointment.dart';

class SystemOverviewScreen extends StatelessWidget {
  const SystemOverviewScreen({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context) {
    if (role != UserRole.administrator) {
      return Scaffold(
        appBar: AppBar(title: const Text('System overview')),
        body: const EmptyState(
          icon: Icons.lock_outline_rounded,
          title: 'Administrators only',
          message: 'Administrator access is required to view system analytics.',
        ),
      );
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        UserRepository.instance,
        ServiceRepository.instance,
        SupportRequestRepository.instance,
      ]),
      builder: (context, _) {
        final users = UserRepository.instance.users;
        final services = ServiceRepository.instance.services;
        final requests = SupportRequestRepository.instance.requests;
        const cases = demoCases;
        final appointments = demoAppointments;

        final activeUsers = users.where((user) => user.isActive).length;
        final verifiedServices =
            services.where((service) => service.isVerified).length;
        final availableServices = services
            .where((service) =>
                service.availability == ServiceAvailability.available)
            .length;

        final now = DateTime.now();
        final overdueAppointments = appointments.where((appointment) {
          final unfinished =
              appointment.status != AppointmentStatus.completed &&
                  appointment.status != AppointmentStatus.cancelled;
          return unfinished && appointment.scheduledAt.isBefore(now);
        }).length;

        final metrics = <Widget>[
          StatTile(
            icon: Icons.people_outline,
            label: 'Demo accounts',
            value: '${users.length}',
          ),
          StatTile(
            icon: Icons.verified_user_outlined,
            label: 'Active accounts',
            value: '$activeUsers',
            color: StatusColors.success,
          ),
          StatTile(
            icon: Icons.medical_services_outlined,
            label: 'Services',
            value: '${services.length}',
            color: StatusColors.info,
          ),
          StatTile(
            icon: Icons.verified_outlined,
            label: 'Verified services',
            value: '$verifiedServices',
            color: const Color(0xFF6B4E9B),
          ),
          StatTile(
            icon: Icons.support_agent_outlined,
            label: 'Support requests',
            value: '${requests.length}',
            color: StatusColors.warning,
          ),
          StatTile(
            icon: Icons.folder_outlined,
            label: 'Demo cases',
            value: '${cases.length}',
          ),
          StatTile(
            icon: Icons.calendar_month_outlined,
            label: 'Appointments',
            value: '${appointments.length}',
            color: StatusColors.info,
          ),
          StatTile(
            icon: Icons.event_busy_outlined,
            label: 'Overdue follow-ups',
            value: '$overdueAppointments',
            color: overdueAppointments > 0
                ? StatusColors.danger
                : StatusColors.success,
          ),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('System overview')),
          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future<void>.delayed(const Duration(milliseconds: 250));
              },
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  const PageHero(
                    title: 'Platform administration',
                    subtitle:
                        'A summary of SAFE-LINK demonstration records and activity.',
                    icon: Icons.analytics_outlined,
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader('Platform snapshot'),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth > 600 ? 4 : 2;
                      const gap = 12.0;
                      final width =
                          (constraints.maxWidth - gap * (columns - 1)) /
                              columns;

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: [
                          for (final tile in metrics)
                            SizedBox(width: width, child: tile),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  _BreakdownSection(
                    title: 'User accounts',
                    subtitle: 'Account status',
                    counts: {
                      'Active': activeUsers,
                      'Inactive': users.length - activeUsers,
                    },
                  ),
                  _BreakdownSection(
                    title: 'Service directory',
                    subtitle: 'Verification and availability',
                    counts: {
                      'Verified': verifiedServices,
                      'Pending verification':
                          services.length - verifiedServices,
                      'Available': availableServices,
                      'Limited capacity': services
                          .where((s) =>
                              s.availability == ServiceAvailability.limited)
                          .length,
                      'Unavailable': services
                          .where((s) =>
                              s.availability ==
                              ServiceAvailability.unavailable)
                          .length,
                    },
                  ),
                  _BreakdownSection(
                    title: 'Support requests',
                    subtitle: 'Current request status',
                    counts: {
                      for (final status in SupportRequestStatus.values)
                        status.label:
                            requests.where((r) => r.status == status).length,
                    },
                  ),
                  _BreakdownSection(
                    title: 'Request priorities',
                    subtitle: 'Support request urgency',
                    counts: {
                      for (final priority in SupportRequestPriority.values)
                        priority.label: requests
                            .where((r) => r.priority == priority)
                            .length,
                    },
                  ),
                  _BreakdownSection(
                    title: 'Case management',
                    subtitle: 'Demonstration case status',
                    counts: {
                      for (final status in CaseStatus.values)
                        status.label:
                            cases.where((c) => c.status == status).length,
                    },
                  ),
                  _BreakdownSection(
                    title: 'Follow-up appointments',
                    subtitle: 'Demonstration appointment status',
                    counts: {
                      for (final status in AppointmentStatus.values)
                        status.label: appointments
                            .where((a) => a.status == status)
                            .length,
                    },
                  ),
                  const SizedBox(height: 4),
                  const InfoBanner(
                    icon: Icons.info_outline_rounded,
                    tone: BannerTone.warning,
                    title: 'Demonstration analytics only',
                    message: 'These figures use synthetic records, not real '
                        'platform usage or survivor statistics. User, service '
                        'and support-request figures update from shared '
                        'in-memory repositories. Case and appointment figures '
                        'use the original demo datasets and do not reflect '
                        'edits made inside those screens. All changes are '
                        'temporary and reset when the app restarts.',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BreakdownSection extends StatelessWidget {
  const _BreakdownSection({
    required this.title,
    required this.subtitle,
    required this.counts,
  });

  final String title;
  final String subtitle;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = counts.values.fold<int>(0, (sum, value) => sum + value);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              for (final entry in counts.entries) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      '${entry.value}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : entry.value / total,
                    minHeight: 8,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
