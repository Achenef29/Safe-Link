import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/service_repository.dart';
import '../models/service_record.dart';

class ServiceManagementScreen extends StatefulWidget {
  const ServiceManagementScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<ServiceManagementScreen> createState() =>
      _ServiceManagementScreenState();
}

class _ServiceManagementScreenState extends State<ServiceManagementScreen> {
  late final ServiceRepository repository;

  List<ServiceRecord> get services => repository.services;

  bool get isAdministrator => widget.role == UserRole.administrator;

  bool get isProvider => widget.role == UserRole.serviceProvider;

  @override
  void initState() {
    super.initState();
    repository = ServiceRepository.instance;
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
    super.dispose();
  }

  List<ServiceRecord> get visibleServices {
    if (isAdministrator) return services;

    // The provider role is assigned one fictional provider account.
    return services
        .where((service) => service.providerName == 'Demo Health Organization')
        .toList();
  }

  int get pendingVerification =>
      services.where((service) => !service.isVerified).length;

  void saveService(ServiceRecord service) {
    repository.save(service);
  }

  void toggleVerification(ServiceRecord service) {
    final updated = service.copyWith(isVerified: !service.isVerified);
    saveService(updated);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          updated.isVerified
              ? 'Demonstration listing marked as verified.'
              : 'Demonstration listing verification removed.',
        ),
      ),
    );
  }

  Future<void> openServiceForm({ServiceRecord? existing}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descriptionController =
        TextEditingController(text: existing?.description ?? '');
    final locationController =
        TextEditingController(text: existing?.location ?? '');
    final eligibilityController =
        TextEditingController(text: existing?.eligibility ?? '');
    final capacityController = TextEditingController(
      text: (existing?.maximumCapacity ?? 10).toString(),
    );
    final slotsController = TextEditingController(
      text: (existing?.availableSlots ?? 10).toString(),
    );

    String category = existing?.category ?? 'Health';
    ServiceAvailability availability =
        existing?.availability ?? ServiceAvailability.available;
    String? formError;

    final result = await showDialog<ServiceRecord>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, updateDialog) {
            return AlertDialog(
              title: Text(
                existing == null ? 'Register a service' : 'Edit service',
              ),
              content: SizedBox(
                width: 440,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (formError != null) ...[
                        InfoBanner(
                          icon: Icons.error_outline_rounded,
                          tone: BannerTone.urgent,
                          message: formError!,
                        ),
                        const SizedBox(height: 14),
                      ],
                      field(nameController, 'Service name'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Service category',
                        ),
                        items: const [
                          'Health',
                          'Psychosocial',
                          'Legal',
                          'Shelter',
                          'Protection',
                        ].map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            updateDialog(() => category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      field(descriptionController, 'Description', maxLines: 3),
                      const SizedBox(height: 12),
                      field(locationController, 'Service location'),
                      const SizedBox(height: 12),
                      field(
                        eligibilityController,
                        'Eligibility requirements',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: field(
                              capacityController,
                              'Maximum capacity',
                              number: true,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: field(
                              slotsController,
                              'Available slots',
                              number: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<ServiceAvailability>(
                        initialValue: availability,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Availability',
                        ),
                        items: ServiceAvailability.values.map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value.label),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            updateDialog(() => availability = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final description = descriptionController.text.trim();
                    final location = locationController.text.trim();
                    final eligibility = eligibilityController.text.trim();
                    final capacity = int.tryParse(capacityController.text);
                    final slots = int.tryParse(slotsController.text);

                    if (name.isEmpty ||
                        description.isEmpty ||
                        location.isEmpty ||
                        eligibility.isEmpty ||
                        capacity == null ||
                        slots == null ||
                        capacity < 1 ||
                        slots < 0 ||
                        slots > capacity) {
                      updateDialog(() {
                        formError =
                            'Complete all fields and check the capacity values.';
                      });
                      return;
                    }

                    if (availability == ServiceAvailability.unavailable &&
                        slots != 0) {
                      updateDialog(() {
                        formError =
                            'Set available slots to zero for an unavailable service.';
                      });
                      return;
                    }

                    if (availability == ServiceAvailability.available &&
                        slots == 0) {
                      updateDialog(() {
                        formError =
                            'An available service must have at least one slot.';
                      });
                      return;
                    }

                    final record = ServiceRecord(
                      id: existing?.id ??
                          'SRV-${DateTime.now().microsecondsSinceEpoch}',
                      name: name,
                      category: category,
                      description: description,
                      providerName:
                          existing?.providerName ?? 'Demo Health Organization',
                      location: location,
                      eligibility: eligibility,
                      availability: availability,
                      maximumCapacity: capacity,
                      availableSlots: slots,
                      isVerified: existing?.isVerified ?? false,
                    );

                    Navigator.pop(dialogContext, record);
                  },
                  child: const Text('Save service'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    eligibilityController.dispose();
    capacityController.dispose();
    slotsController.dispose();

    if (result != null && mounted) {
      saveService(result);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Service saved in local demonstration data.'),
        ),
      );
    }
  }

  Widget field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      inputFormatters:
          number ? [FilteringTextInputFormatter.digitsOnly] : null,
      textCapitalization: number
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = visibleServices;
    final available = items
        .where((item) => item.availability == ServiceAvailability.available)
        .length;
    final limited = items
        .where((item) => item.availability == ServiceAvailability.limited)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAdministrator ? 'Service Verification' : 'Manage Services',
        ),
      ),
      floatingActionButton: isProvider
          ? FloatingActionButton.extended(
              onPressed: () => openServiceForm(),
              icon: const Icon(Icons.add),
              label: const Text('Register service'),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            PageHero(
              title: isAdministrator
                  ? 'Provider oversight'
                  : 'Service capacity workspace',
              subtitle: isAdministrator
                  ? '$pendingVerification listings awaiting verification'
                  : 'Keep service information and availability up to date.',
              icon: isAdministrator
                  ? Icons.verified_user_outlined
                  : Icons.medical_services_outlined,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.list_alt_rounded,
                    label: 'Total',
                    value: '${items.length}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    icon: Icons.check_circle_outline_rounded,
                    label: 'Available',
                    value: '$available',
                    color: StatusColors.success,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    icon: Icons.timelapse_rounded,
                    label: 'Limited',
                    value: '$limited',
                    color: StatusColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: SectionHeader(
                    isAdministrator ? 'All service listings' : 'Your services',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${items.length} records',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (items.isEmpty)
              const EmptyState(
                icon: Icons.medical_services_outlined,
                title: 'No service listings',
                message: 'No service listings are available.',
              )
            else
              ...items.map(buildServiceCard),
            const SizedBox(height: 8),
            const InfoBanner(
              icon: Icons.info_outline_rounded,
              tone: BannerTone.warning,
              message: 'Demonstration only. Listings, capacity and '
                  'verification changes are local and are not evidence of '
                  'real service availability or provider accreditation.',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildServiceCard(ServiceRecord service) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColor = availabilityColor(service.availability);
    final fraction = service.maximumCapacity <= 0
        ? 0.0
        : (service.availableSlots / service.maximumCapacity).clamp(0.0, 1.0);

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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(service.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          '${service.category} • ${service.providerName}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    service.isVerified
                        ? Icons.verified_rounded
                        : Icons.pending_outlined,
                    color: service.isVerified
                        ? scheme.primary
                        : StatusColors.warning,
                    semanticLabel: service.isVerified
                        ? 'Verified demo listing'
                        : 'Pending review',
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusPill(
                    label: service.availability.label,
                    color: statusColor,
                  ),
                  StatusPill(
                    label: service.isVerified
                        ? 'Verified demo'
                        : 'Pending review',
                    color: service.isVerified
                        ? scheme.primary
                        : StatusColors.warning,
                    showDot: false,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Icon(Icons.location_on_outlined,
                      size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      service.location,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    '${service.availableSlots}/${service.maximumCapacity} slots',
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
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
              if (isProvider) ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => openServiceForm(existing: service),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit listing'),
                ),
              ],
              if (isAdministrator) ...[
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => toggleVerification(service),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: Icon(
                    service.isVerified
                        ? Icons.remove_circle_outline
                        : Icons.verified_outlined,
                    size: 18,
                  ),
                  label: Text(
                    service.isVerified
                        ? 'Remove demo verification'
                        : 'Mark demo listing verified',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
