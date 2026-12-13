import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../case_management/data/demo_cases.dart';
import '../../case_management/models/case_record.dart';
import '../../follow_ups/data/demo_appointments.dart';
import '../../follow_ups/models/follow_up_appointment.dart';
import '../../referrals/data/demo_referrals.dart';
import '../../referrals/models/referral.dart';
import '../../services/data/service_repository.dart';
import '../../support_requests/data/support_request_repository.dart';
import '../../support_requests/models/support_request.dart';
import '../../user_management/data/user_repository.dart';

class SystemOverviewScreen extends StatelessWidget {
  const SystemOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('System overview')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            UserRepository.instance,
            ServiceRepository.instance,
            SupportRequestRepository.instance,
          ]),
          builder: (context, _) => _content(context),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final users = UserRepository.instance.users;
    final services = ServiceRepository.instance.services;
    final requests = SupportRequestRepository.instance.requests;
    final now = DateTime.now();

    final activeUsers = users.where((u) => u.isActive).length;
    final verified = services.where((s) => s.isVerified).length;
    final openCases =
        demoCases.where((c) => c.status != CaseStatus.closed).length;
    final pendingReferrals =
        demoReferrals.where((r) => r.status == ReferralStatus.pending).length;
    final pendingRequests = requests
        .where((r) => r.status == SupportRequestStatus.pending)
        .length;
    final overdue = demoAppointments
        .where((a) =>
            a.scheduledAt.isBefore(now) &&
            a.status != AppointmentStatus.completed &&
            a.status != AppointmentStatus.cancelled)
        .length;

    const caseColors = [
      StatusColors.neutral,
      StatusColors.warning,
      AppColors.teal,
      StatusColors.info,
      StatusColors.success,
    ];
    const referralColors = [
      StatusColors.warning,
      StatusColors.info,
      AppColors.teal,
      StatusColors.success,
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        const PageHero(
          title: 'Platform snapshot',
          subtitle: 'A summary of activity across the demonstration data.',
          icon: Icons.analytics_outlined,
        ),
        const SizedBox(height: 24),
        const SectionHeader('People and services'),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.people_outline,
                label: 'Accounts',
                value: '${users.length}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: Icons.check_circle_outline,
                label: 'Active accounts',
                value: '$activeUsers',
                color: StatusColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.verified_outlined,
                label: 'Verified services',
                value: '$verified',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: Icons.pending_outlined,
                label: 'Awaiting review',
                value: '${services.length - verified}',
                color: StatusColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader('Needs attention'),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.folder_open_outlined,
                label: 'Open cases',
                value: '$openCases',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: Icons.route_outlined,
                label: 'Pending referrals',
                value: '$pendingReferrals',
                color: StatusColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.inbox_outlined,
                label: 'Pending requests',
                value: '$pendingRequests',
                color: StatusColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: Icons.warning_amber_rounded,
                label: 'Overdue follow-ups',
                value: '$overdue',
                color: overdue == 0
                    ? StatusColors.success
                    : StatusColors.danger,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader('Cases by status'),
        _BreakdownCard(
          slices: [
            for (var i = 0; i < CaseStatus.values.length; i++)
              _Slice(
                CaseStatus.values[i].label,
                demoCases.where((c) => c.status == CaseStatus.values[i]).length,
                caseColors[i],
              ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader('Referrals by status'),
        _BreakdownCard(
          slices: [
            for (var i = 0; i < ReferralStatus.values.length; i++)
              _Slice(
                ReferralStatus.values[i].label,
                demoReferrals
                    .where((r) => r.status == ReferralStatus.values[i])
                    .length,
                referralColors[i],
              ),
          ],
        ),
        const SizedBox(height: 24),
        const InfoBanner(
          icon: Icons.info_outline_rounded,
          tone: BannerTone.warning,
          message: 'Figures come from synthetic demonstration records. '
              'Accounts, services and support requests update live. Case, '
              'referral and follow-up figures show the starting demo data, '
              'because those screens keep their edits locally.',
        ),
      ],
    );
  }
}

class _Slice {
  const _Slice(this.label, this.count, this.color);

  final String label;
  final int count;
  final Color color;
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({required this.slices});

  final List<_Slice> slices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = slices.fold<int>(0, (sum, slice) => sum + slice.count);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (var i = 0; i < slices.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      slices[i].label,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  Text(
                    '${slices[i].count}',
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
                  value: total == 0 ? 0 : slices[i].count / total,
                  minHeight: 8,
                  color: slices[i].color,
                  backgroundColor: scheme.surfaceContainerHighest,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
