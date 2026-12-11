import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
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
  static const teal = Color(0xFF176B67);
  static const deepTeal = Color(0xFF104C49);
  static const ink = Color(0xFF183B39);
  static const background = Color(0xFFF4F8F7);

  late final List<Referral> referrals;

  String selectedFilter = 'All';
  String searchQuery = '';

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

    if (searchQuery.trim().isNotEmpty) {
      final query = searchQuery.toLowerCase();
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
        return const Color(0xFFB7791F);
      case ReferralStatus.accepted:
        return const Color(0xFF3975B8);
      case ReferralStatus.inProgress:
        return teal;
      case ReferralStatus.completed:
        return const Color(0xFF27845B);
    }
  }

  Color statusBackground(ReferralStatus status) {
    switch (status) {
      case ReferralStatus.pending:
        return const Color(0xFFFFF4DF);
      case ReferralStatus.accepted:
        return const Color(0xFFEAF2FC);
      case ReferralStatus.inProgress:
        return const Color(0xFFE6F3F1);
      case ReferralStatus.completed:
        return const Color(0xFFE7F5EC);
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
        behavior: SnackBarBehavior.floating,
        content: Text(
          '${referral.id} updated to ${status.label}. Demo change only.',
        ),
      ),
    );
  }

  Widget heroHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [teal, deepTeal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: teal.withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            top: -25,
            child: Icon(
              Icons.hub_outlined,
              size: 150,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 15,
                      color: Colors.white,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'SAFE-LINK • SUPPORT NETWORK',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                pageTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 9),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 490),
                child: Text(
                  pageSubtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.83),
                    height: 1.5,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: Color(0xFFBDE5D9),
                    size: 16,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'A coordinated pathway to support',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget statCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
    required Color tint,
  }) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE8EFED)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173A38).withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 37,
            width: 37,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 13),
          Text(
            '$value',
            style: const TextStyle(
              color: ink,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              color: Colors.blueGrey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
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

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        statCard(
          title: 'Total referrals',
          value: referrals.length,
          icon: Icons.route_outlined,
          color: teal,
          tint: const Color(0xFFE6F3F1),
        ),
        statCard(
          title: 'Awaiting action',
          value: pending,
          icon: Icons.hourglass_top_rounded,
          color: const Color(0xFFB7791F),
          tint: const Color(0xFFFFF4DF),
        ),
        statCard(
          title: 'Active referrals',
          value: active,
          icon: Icons.sync_rounded,
          color: const Color(0xFF3975B8),
          tint: const Color(0xFFEAF2FC),
        ),
        statCard(
          title: 'Completed',
          value: completed,
          icon: Icons.check_circle_outline_rounded,
          color: const Color(0xFF27845B),
          tint: const Color(0xFFE7F5EC),
        ),
      ],
    );
  }

  Widget searchField() {
    return TextField(
      onChanged: (value) => setState(() => searchQuery = value),
      decoration: InputDecoration(
        hintText: 'Search by service, category or referral ID...',
        hintStyle: const TextStyle(
          color: Color(0xFF91A29F),
          fontSize: 13,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: teal,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE5ECEA)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Color(0xFFE5ECEA)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: teal, width: 1.5),
        ),
      ),
    );
  }

  Widget filterBar() {
    final availableFilters =
        widget.role == UserRole.survivor ? const ['All'] : filters;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: availableFilters.map((filter) {
          final selected = selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: selected,
              showCheckmark: false,
              onSelected: (_) => setState(() => selectedFilter = filter),
              labelStyle: TextStyle(
                color: selected ? Colors.white : const Color(0xFF607572),
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              backgroundColor: Colors.white,
              selectedColor: teal,
              side: BorderSide(
                color: selected ? teal : const Color(0xFFE2EBE8),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 7,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget statusBadge(ReferralStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: statusBackground(status),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: statusColor(status),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            status.label,
            style: TextStyle(
              color: statusColor(status),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget referralCard(Referral referral) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE7EEEC)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173A38).withValues(alpha: 0.035),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF3F1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  categoryIcon(referral.category),
                  color: teal,
                  size: 24,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      referral.serviceName,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      referral.category,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              statusBadge(referral.status),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(height: 1, color: Color(0xFFEDF1F0)),
          ),
          Row(
            children: [
              const Icon(
                Icons.confirmation_number_outlined,
                color: Color(0xFF82938F),
                size: 16,
              ),
              const SizedBox(width: 7),
              Text(
                referral.id,
                style: const TextStyle(
                  color: ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.calendar_today_outlined,
                color: Color(0xFF82938F),
                size: 14,
              ),
              const SizedBox(width: 7),
              Text(
                referral.createdAt,
                style: const TextStyle(
                  color: Colors.blueGrey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          Text(
            referral.description,
            style: const TextStyle(
              color: Color(0xFF647773),
              height: 1.5,
              fontSize: 12,
            ),
          ),
          if (canUpdateStatus) ...[
            const SizedBox(height: 17),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F9F8),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.tune_rounded,
                    color: teal,
                    size: 19,
                  ),
                  const SizedBox(width: 9),
                  const Expanded(
                    child: Text(
                      'Update status',
                      style: TextStyle(
                        color: ink,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<ReferralStatus>(
                    value: referral.status,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(12),
                    style: const TextStyle(
                      color: teal,
                      fontSize: 12,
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
    );
  }

  Widget emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 38,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE7EEEC)),
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: const BoxDecoration(
              color: Color(0xFFEAF3F1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: teal,
              size: 30,
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'No matching referrals',
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Try changing your search or selecting another status filter.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.blueGrey,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget demoNotice() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7E9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF5E6C8)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: Color(0xFFB7791F),
            size: 19,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Demonstration environment. These records are synthetic. '
              'Status updates are temporary and reset when the app restarts. '
              'No real referrals or personal information are transmitted.',
              style: TextStyle(
                color: Color(0xFF785A2C),
                fontSize: 11,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = visibleReferrals;

    return Container(
      color: background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = constraints.maxWidth > 850 ? 32.0 : 18.0;

          return ListView(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 24,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      heroHeader(),
                      if (widget.role != UserRole.survivor) ...[
                        const SizedBox(height: 25),
                        const Text(
                          'Referral insights',
                          style: TextStyle(
                            color: ink,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 13),
                        statistics(),
                      ],
                      const SizedBox(height: 27),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Referral records',
                              style: TextStyle(
                                color: ink,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          Text(
                            '${items.length} records',
                            style: const TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 13),
                      searchField(),
                      const SizedBox(height: 14),
                      filterBar(),
                      const SizedBox(height: 17),
                      demoNotice(),
                      const SizedBox(height: 17),
                      if (items.isEmpty)
                        emptyState()
                      else
                        ...items.map(referralCard),
                      const SizedBox(height: 20),
                      const Center(
                        child: Text(
                          'SAFE-LINK  •  Confidentiality and dignity matter',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF91A29F),
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
