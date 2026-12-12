import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/app_search_field.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/detail_row.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/service_repository.dart';
import '../models/service_record.dart';

class ServiceDirectoryScreen extends StatefulWidget {
  const ServiceDirectoryScreen({
    super.key,
    required this.role,
  });

  final UserRole role;

  @override
  State<ServiceDirectoryScreen> createState() => _ServiceDirectoryScreenState();
}

class _ServiceDirectoryScreenState extends State<ServiceDirectoryScreen> {
  final TextEditingController searchController = TextEditingController();
  final ServiceRepository repository = ServiceRepository.instance;

  String selectedCategory = 'All';

  static const categories = [
    'All',
    'Health',
    'Psychosocial',
    'Legal',
    'Shelter',
    'Protection',
  ];

  @override
  void initState() {
    super.initState();
    repository.addListener(handleRepositoryChange);
  }

  void handleRepositoryChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    repository.removeListener(handleRepositoryChange);
    searchController.dispose();
    super.dispose();
  }

  IconData categoryIcon(String category) {
    switch (category) {
      case 'Health':
        return Icons.local_hospital_outlined;
      case 'Psychosocial':
        return Icons.favorite_outline;
      case 'Legal':
        return Icons.gavel_outlined;
      case 'Shelter':
        return Icons.home_work_outlined;
      case 'Protection':
        return Icons.shield_outlined;
      default:
        return Icons.people_outline;
    }
  }

  Color availabilityColor(ServiceAvailability availability) {
    switch (availability) {
      case ServiceAvailability.available:
        return StatusColors.success;
      case ServiceAvailability.limited:
        return StatusColors.warning;
      case ServiceAvailability.unavailable:
        return StatusColors.danger;
    }
  }

  List<ServiceRecord> get filteredServices {
    final query = searchController.text.trim().toLowerCase();

    return repository.services.where((service) {
      // Only administrator-verified listings appear in the public directory.
      if (!service.isVerified) return false;

      final matchesCategory =
          selectedCategory == 'All' || service.category == selectedCategory;

      final searchableText = [
        service.name,
        service.description,
        service.category,
        service.providerName,
        service.location,
      ].join(' ').toLowerCase();

      final matchesSearch = query.isEmpty || searchableText.contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSurvivor = widget.role == UserRole.survivor;
    final services = filteredServices;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        PageHero(
          title: isSurvivor ? 'Support services' : 'Service directory',
          subtitle:
              'Explore verified demonstration listings and their reported capacity.',
          icon: Icons.medical_services_outlined,
        ),
        const SizedBox(height: 16),
        const InfoBanner(
          icon: Icons.info_outline_rounded,
          tone: BannerTone.warning,
          message: 'Demo information only. Verification and capacity are '
              'fictional and do not confirm real providers or available '
              'services.',
        ),
        const SizedBox(height: 20),
        AppSearchField(
          controller: searchController,
          hint: 'Search support services',
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        ChipFilterBar(
          options: categories,
          selected: selectedCategory,
          onSelected: (value) => setState(() => selectedCategory = value),
        ),
        const SizedBox(height: 18),
        Text(
          '${services.length} services found',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        if (services.isEmpty)
          const EmptyState(
            title: 'No services found',
            message: 'Try another search or category.',
          )
        else
          ...services.map(serviceCard),
      ],
    );
  }

  Widget serviceCard(ServiceRecord service) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColor = availabilityColor(service.availability);
    final fraction = service.maximumCapacity <= 0
        ? 0.0
        : (service.availableSlots / service.maximumCapacity).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showServiceDetails(service),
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
                        categoryIcon(service.category),
                        color: scheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(service.name,
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${service.category} • ${service.location}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    StatusPill(
                      label: service.availability.label,
                      color: statusColor,
                    ),
                    const Spacer(),
                    Text(
                      '${service.availableSlots} of ${service.maximumCapacity} demo slots',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 6,
                    color: statusColor,
                    backgroundColor: scheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showServiceDetails(ServiceRecord service) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        bool consentGiven = false;

        return StatefulBuilder(
          builder: (context, updateSheet) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  22,
                  4,
                  22,
                  22 + MediaQuery.of(context).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              categoryIcon(service.category),
                              color: scheme.primary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(service.name,
                                    style: theme.textTheme.titleLarge),
                                const SizedBox(height: 6),
                                StatusPill(
                                  label: service.availability.label,
                                  color: availabilityColor(
                                      service.availability),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        service.description,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.55),
                      ),
                      const SizedBox(height: 18),
                      LabeledText('Category', service.category),
                      LabeledText('Provider', service.providerName),
                      LabeledText('Location', service.location),
                      LabeledText('Eligibility', service.eligibility),
                      LabeledText(
                        'Reported capacity',
                        '${service.availableSlots} of ${service.maximumCapacity} demo slots',
                      ),
                      const Divider(height: 32),
                      Text(
                        'Demonstration referral request',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'No referral will be sent or stored. This prototype only demonstrates a consent step.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: consentGiven,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text(
                          'I understand this is a demonstration and agree to continue.',
                        ),
                        onChanged: (value) {
                          updateSheet(() {
                            consentGiven = value ?? false;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: consentGiven
                              ? () {
                                  Navigator.pop(sheetContext);
                                  ScaffoldMessenger.of(this.context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Demo only: no referral was created or transmitted.',
                                        ),
                                      ),
                                    );
                                }
                              : null,
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text('Continue'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
