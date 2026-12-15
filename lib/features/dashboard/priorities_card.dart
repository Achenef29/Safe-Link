import 'package:flutter/material.dart';

import '../../core/theme/status_colors.dart';
import '../follow_ups/data/demo_appointments.dart';
import '../follow_ups/models/follow_up_appointment.dart';
import '../referrals/data/demo_referrals.dart';
import '../referrals/models/referral.dart';
import '../safety/data/safety_repository.dart';
import '../safety/models/safety_session.dart';
import '../support_requests/data/support_request_repository.dart';
import '../support_requests/models/support_request.dart';

class _Priority {
  const _Priority(this.icon, this.label, this.count, this.color, this.onTap);

  final IconData icon;
  final String label;
  final int count;
  final Color color;
  final VoidCallback onTap;
}

/// A case worker's work queue: what needs attention first.
class PrioritiesCard extends StatelessWidget {
  const PrioritiesCard({
    super.key,
    required this.onSafety,
    required this.onRequests,
    required this.onFollowUps,
    required this.onReferrals,
  });

  final VoidCallback onSafety;
  final VoidCallback onRequests;
  final VoidCallback onFollowUps;
  final VoidCallback onReferrals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListenableBuilder(
      listenable: Listenable.merge([
        SafetyRepository.instance,
        SupportRequestRepository.instance,
      ]),
      builder: (context, _) {
        final live =
            SafetyRepository.instance.sessions.where((s) => s.isLive).toList();
        final waiting = live
            .where((s) =>
                s.isEmergency && s.status == SafetySessionStatus.active)
            .length;
        final sharing = live.length - waiting;
        final pendingRequests = SupportRequestRepository.instance.requests
            .where((r) => r.status == SupportRequestStatus.pending)
            .length;
        final now = DateTime.now();
        final overdue = demoAppointments
            .where((a) =>
                a.scheduledAt.isBefore(now) &&
                a.status != AppointmentStatus.completed &&
                a.status != AppointmentStatus.cancelled)
            .length;
        final pendingReferrals = demoReferrals
            .where((r) => r.status == ReferralStatus.pending)
            .length;

        final rows = <_Priority>[
          if (waiting > 0)
            _Priority(Icons.warning_amber_rounded, 'Emergency alerts waiting',
                waiting, StatusColors.danger, onSafety),
          if (sharing > 0)
            _Priority(Icons.my_location_rounded, 'Survivors sharing location',
                sharing, StatusColors.info, onSafety),
          if (pendingRequests > 0)
            _Priority(Icons.inbox_outlined, 'Support requests to review',
                pendingRequests, StatusColors.warning, onRequests),
          if (overdue > 0)
            _Priority(Icons.event_busy_outlined, 'Overdue follow-ups',
                overdue, StatusColors.warning, onFollowUps),
          if (pendingReferrals > 0)
            _Priority(Icons.route_outlined, 'Referrals awaiting action',
                pendingReferrals, StatusColors.info, onReferrals),
        ];

        return Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.bolt_rounded, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text('Needs attention today',
                        style: theme.textTheme.titleMedium),
                  ],
                ),
                const SizedBox(height: 8),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle_rounded,
                            color: StatusColors.success),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'You are all caught up. Nothing needs attention '
                            'right now.',
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  for (final row in rows) _row(context, row),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _row(BuildContext context, _Priority row) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: row.onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: row.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(row.icon, color: row.color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                row.label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Container(
              constraints: const BoxConstraints(minWidth: 28),
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: row.color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                '${row.count}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}
