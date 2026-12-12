import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/app_search_field.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/demo_referrals.dart';
import '../models/referral.dart';

class ReferralManagementScreen extends StatefulWidget {
  const ReferralManagementScreen({
    super.key,
    required this.role,
  });

  final UserRole role;

  @override
  State<ReferralManagementScreen> createState() =>
      _ReferralManagementScreenState();
}

class _ReferralManagementScreenState extends State<ReferralManagementScreen> {
  late final List<Referral> referrals;
  final searchController = TextEditingController();

  String selectedFilter = 'All';

  final filters = const [
    'All',
    'Pending',
    'Accepted',
    'In Progress',
    'Completed',
  ];

  @override
  void initState() {
    super.initState();
    referrals = List<Referral>.of(demoReferrals);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  String get pageTitle {
    switch (widget.role) {
      case UserRole.survivor:
        return 'My referrals';
      case UserRole.serviceProvider:
        return 'Incoming referrals';
      case UserRole.caseWorker:
        return 'Referral tracking';
      case UserRole.administrator:
        return 'Referral overview';
    }
  }

  String get pageSubtitle {
    switch (widget.role) {
      case UserRole.survivor:
        return 'Follow your support journey and stay informed about progress.';
      case UserRole.serviceProvider:
        return 'Review requests and coordinate support services.';
      case UserRole.caseWorker:
        return 'Monitor referral progress and coordinate follow-up activities.';
      case UserRole.administrator:
        return 'Monitor referral activity across the platform.';
    }
  }

  bool get canUpdateStatus =>
      widget.role == UserRole.serviceProvider ||
      widget.role == UserRole.caseWorker;

  List<Referral> get visibleReferrals {
    var result = referrals.toList();

    if (widget.role == UserRole.survivor) {
      result = result.where((item) => item.id == 'REF-001').toList();
    }

    if (selectedFilter != 'All') {
      result =
          result.where((item) => item.status.label == selectedFilter).toList();
    }

    final query = searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((item) {
        return item.serviceName.toLowerCase().contains(query) ||
            item.category.toLowerCase().contains(query) ||
            item.id.toLowerCase().contains(query);
      }).toList();
    }

    return result;
  }

  Color statusColor(ReferralStatus status) {
    switch (status) {
      case ReferralStatus.pending:
        return StatusColors.warning;
      case ReferralStatus.accepted:
        return StatusColors.info;
      case ReferralStatus.inProgress:
        return AppColors.teal;
      case ReferralStatus.completed:
        return StatusColors.success;
    }
  }

  IconData categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'health':
        return Icons.health_and_safety_outlined;
      case 'psychosocial':
        return Icons.psychology_outlined;
      case 'legal':
        return Icons.gavel_rounded;
      case 'shelter':
        return Icons.home_work_outlined;
      case 'protection':
        return Icons.shield_outlined;
      default:
        return Icons.support_agent_rounded;
    }
  }

  void updateStatus(Referral referral, ReferralStatus? status) {
    if (status == null) return;

    setState(() {
      final index = referrals.indexWhere((item) => item.id == referral.id);
      if (index != -1) {
        referrals[index] = referrals[index].copyWith(status: status);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${referral.id} updated to ${status.label}. Demo change only.',
        ),
      ),
    );
  }

  Widget statistics() {
    final pending =
        referrals.where((item) => item.status == ReferralStatus.pending).length;
    final active = referrals
        .where((item) =>
            item.status == ReferralStatus.accepted ||
            item.status == ReferralStatus.inProgress)
        .length;
    final completed = referrals
        .where((item) => item.status == ReferralStatus.completed)
        .length;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.route_outlined,
                label: 'Total referrals',
                value: '${referrals.length}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: Icons.hourglass_top_rounded,
                label: 'Awaiting action',
                value: '$pending',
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
                icon: Icons.sync_rounded,
                label: 'Active',
                value: '$active',
                color: StatusColors.info,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(
                icon: Icons.check_circle_outline_rounded,
                label: 'Completed',
                value: '$completed',
                color: StatusColors.success,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget referralCard(Referral referral) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      categoryIcon(referral.category),
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(referral.serviceName,
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          referral.category,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    label: referral.status.label,
                    color: statusColor(referral.status),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                referral.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.confirmation_number_outlined,
                      size: 16, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text(
                    referral.id,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.calendar_today_outlined,
                      size: 14, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Text(
                    referral.createdAt,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              if (canUpdateStatus) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 6, 10, 6),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.tune_rounded, color: scheme.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Update status',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      DropdownButton<ReferralStatus>(
                        value: referral.status,
                        underline: const SizedBox.shrink(),
                        borderRadius: BorderRadius.circular(14),
                        style: TextStyle(
                          color: scheme.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                        items: ReferralStatus.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(status.label),
                          );
                        }).toList(),
                        onChanged: (status) => updateStatus(referral, status),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = visibleReferrals;
    final isSurvivor = widget.role == UserRole.survivor;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        PageHero(
          title: pageTitle,
          subtitle: pageSubtitle,
          icon: Icons.route_rounded,
        ),
        if (!isSurvivor) ...[
          const SizedBox(height: 24),
          const SectionHeader('Referral insights'),
          statistics(),
        ],
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(child: SectionHeader('Referral records')),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${items.length} records',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        AppSearchField(
          controller: searchController,
          hint: 'Search by service, category or ID',
          onChanged: (_) => setState(() {}),
        ),
        if (!isSurvivor) ...[
          const SizedBox(height: 12),
          ChipFilterBar(
            options: filters,
            selected: selectedFilter,
            onSelected: (value) => setState(() => selectedFilter = value),
          ),
        ],
        const SizedBox(height: 16),
        const InfoBanner(
          icon: Icons.info_outline_rounded,
          tone: BannerTone.warning,
          message: 'Demonstration environment. These records are synthetic. '
              'Status updates are temporary and reset when the app restarts. '
              'No real referrals or personal information are transmitted.',
        ),
        const SizedBox(height: 16),
        if (items.isEmpty)
          const EmptyState(
            title: 'No matching referrals',
            message: 'Try changing your search or selecting another status.',
          )
        else
          ...items.map(referralCard),
      ],
    );
  }
}
