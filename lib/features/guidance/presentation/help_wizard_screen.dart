import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/detail_row.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../safety/presentation/safety_center_screen.dart';
import '../../services/data/service_repository.dart';
import '../../services/models/service_record.dart';
import '../../support_requests/data/support_request_repository.dart';
import '../../support_requests/models/support_request.dart';
import '../../support_requests/presentation/support_request_screen.dart';

class _Need {
  const _Need(this.label, this.category, this.icon);

  final String label;
  final String? category;
  final IconData icon;
}

class _Urgency {
  const _Urgency(this.label, this.subtitle, this.priority);

  final String label;
  final String subtitle;
  final SupportRequestPriority priority;
}

class _ContactChoice {
  const _ContactChoice(this.label, this.value, this.icon);

  final String label;
  final String value;
  final IconData icon;
}

class HelpWizardScreen extends StatefulWidget {
  const HelpWizardScreen({super.key});

  @override
  State<HelpWizardScreen> createState() => _HelpWizardScreenState();
}

class _HelpWizardScreenState extends State<HelpWizardScreen> {
  static const _needs = [
    _Need('Medical care or a health check', 'Health',
        Icons.local_hospital_outlined),
    _Need('Someone to talk to', 'Psychosocial', Icons.favorite_outline),
    _Need('Legal information', 'Legal', Icons.gavel_outlined),
    _Need('A safe place to stay', 'Shelter', Icons.home_work_outlined),
    _Need('Protection from harm', 'Protection', Icons.shield_outlined),
    _Need('I am not sure yet', null, Icons.help_outline_rounded),
  ];

  static const _urgencies = [
    _Urgency(
      'Today if possible',
      'This will be marked as a higher priority.',
      SupportRequestPriority.elevated,
    ),
    _Urgency(
      'In the next few days',
      'A normal request.',
      SupportRequestPriority.routine,
    ),
    _Urgency(
      'I am just looking for information',
      'No rush.',
      SupportRequestPriority.routine,
    ),
  ];

  static const _contacts = [
    _ContactChoice(
      'In-app messages only',
      'In-app communication',
      Icons.chat_bubble_outline_rounded,
    ),
    _ContactChoice('A phone call', 'Phone call', Icons.phone_outlined),
    _ContactChoice('A text message', 'Text message', Icons.sms_outlined),
    _ContactChoice(
      'Please do not contact me yet',
      'No contact preference',
      Icons.do_not_disturb_on_outlined,
    ),
  ];

  static const _times = [
    'Any suitable time',
    'Morning',
    'Afternoon',
    'Evening',
  ];

  static const _requestCategory = {
    'Health': 'Health and wellbeing',
    'Psychosocial': 'Psychosocial support',
    'Legal': 'Legal information',
    'Shelter': 'Shelter information',
    'Protection': 'Protection services',
  };

  int step = 0;
  bool sent = false;
  final Set<String> needs = {};
  _Urgency urgency = _urgencies.first;
  _ContactChoice contact = _contacts.first;
  String time = _times.first;

  List<String> get selectedCategories => needs
      .map((label) => _needs.firstWhere((n) => n.label == label).category)
      .whereType<String>()
      .toList();

  void toggleNeed(String label) {
    final unsure = _needs.last.label;
    setState(() {
      if (label == unsure) {
        needs
          ..clear()
          ..add(label);
      } else {
        needs.remove(unsure);
        if (!needs.remove(label)) needs.add(label);
      }
    });
  }

  List<ServiceRecord> get recommended {
    final categories = selectedCategories;
    int rank(ServiceAvailability a) => switch (a) {
          ServiceAvailability.available => 0,
          ServiceAvailability.limited => 1,
          ServiceAvailability.unavailable => 2,
        };

    final list = ServiceRepository.instance.services.where((service) {
      return service.isVerified &&
          (categories.isEmpty || categories.contains(service.category));
    }).toList()
      ..sort((a, b) =>
          rank(a.availability).compareTo(rank(b.availability)));

    return list.take(4).toList();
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

  void _send() {
    final now = DateTime.now();
    final categories = selectedCategories;
    final category = categories.isEmpty
        ? 'Other support'
        : _requestCategory[categories.first] ?? 'Other support';

    SupportRequestRepository.instance.add(
      SupportRequest(
        id: 'REQ-${now.microsecondsSinceEpoch}',
        supportCategory: category,
        description: 'Looking for: ${needs.join(', ')}. '
            'Timing: ${urgency.label}. Created from the step-by-step guide.',
        preferredContact: contact.value,
        preferredTime: time,
        createdAt: '${now.day.toString().padLeft(2, '0')}/'
            '${now.month.toString().padLeft(2, '0')}/'
            '${now.year}',
        status: SupportRequestStatus.pending,
        priority: urgency.priority,
        assignedTeam: 'Not yet assigned',
      ),
    );

    setState(() => sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Get help step by step')),
      bottomNavigationBar: (!sent && step < 3) ? _navBar() : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: sent
              ? [_sentView()]
              : [
                  InfoBanner(
                    icon: Icons.health_and_safety_outlined,
                    tone: BannerTone.urgent,
                    title: 'Are you in danger right now?',
                    message: 'Open the safety center',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const SafetyCenterScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _progress(),
                  const SizedBox(height: 20),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: KeyedSubtree(
                      key: ValueKey(step),
                      child: _stepContent(),
                    ),
                  ),
                ],
        ),
      ),
    );
  }

  Widget _progress() {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          step < 3 ? 'Step ${step + 1} of 3' : 'Your options',
          style: TextStyle(
            color: scheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: (step + 1) / 4,
            minHeight: 8,
            backgroundColor: scheme.surfaceContainerHighest,
          ),
        ),
      ],
    );
  }

  Widget _navBar() {
    final canNext = step != 0 || needs.isNotEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
        child: Row(
          children: [
            if (step > 0) ...[
              OutlinedButton(
                onPressed: () => setState(() => step--),
                child: const Text('Back'),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: FilledButton(
                onPressed: canNext ? () => setState(() => step++) : null,
                child: Text(step == 2 ? 'See my options' : 'Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepContent() {
    switch (step) {
      case 0:
        return _needsStep();
      case 1:
        return _urgencyStep();
      case 2:
        return _contactStep();
      default:
        return _resultStep();
    }
  }

  Widget _heading(String title, String subtitle) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _choice({
    required bool selected,
    required IconData icon,
    required String label,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
        child: Card(
          clipBehavior: Clip.antiAlias,
          color: selected ? scheme.primaryContainer : scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    icon,
                    color: selected ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: theme.textTheme.titleMedium),
                        if (subtitle != null)
                          Text(
                            subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked,
                    color: selected ? scheme.primary : scheme.outline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _needsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(
          'What kind of support would help?',
          'Choose any that apply. You can change your mind later.',
        ),
        for (final need in _needs)
          _choice(
            selected: needs.contains(need.label),
            icon: need.icon,
            label: need.label,
            onTap: () => toggleNeed(need.label),
          ),
        if (needs.isEmpty)
          Text(
            'Choose at least one to continue.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
      ],
    );
  }

  Widget _urgencyStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(
          'How soon would you like support?',
          'This helps the team understand what to look at first.',
        ),
        for (final option in _urgencies)
          _choice(
            selected: urgency == option,
            icon: Icons.schedule_outlined,
            label: option.label,
            subtitle: option.subtitle,
            onTap: () => setState(() => urgency = option),
          ),
      ],
    );
  }

  Widget _contactStep() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(
          'How can we reach you?',
          'Choose the way that feels safest for you.',
        ),
        for (final option in _contacts)
          _choice(
            selected: contact == option,
            icon: option.icon,
            label: option.label,
            onTap: () => setState(() => contact = option),
          ),
        const SizedBox(height: 10),
        Text('Best time', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        ChipFilterBar(
          options: _times,
          selected: time,
          onSelected: (value) => setState(() => time = value),
        ),
      ],
    );
  }

  Widget _resultStep() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final services = recommended;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _heading(
          'Here is what we found',
          'Based on your answers. Nothing has been sent yet.',
        ),
        const SectionHeader('Services that may help'),
        if (services.isEmpty)
          const EmptyState(
            title: 'No matching services',
            message: 'You can still send a request and the team will help '
                'find options.',
          )
        else
          for (final service in services)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(service.name,
                                style: theme.textTheme.titleMedium),
                            Text(
                              '${service.category} • ${service.location}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusPill(
                        label: service.availability.label,
                        color: availabilityColor(service.availability),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        const SizedBox(height: 12),
        const SectionHeader('Your request'),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
            child: Column(
              children: [
                DetailRow(
                  icon: Icons.volunteer_activism_outlined,
                  label: 'Support',
                  value: needs.join(', '),
                ),
                DetailRow(
                  icon: Icons.schedule_outlined,
                  label: 'Timing',
                  value: urgency.label,
                ),
                DetailRow(
                  icon: Icons.phone_in_talk_outlined,
                  label: 'Contact',
                  value: contact.label,
                ),
                DetailRow(
                  icon: Icons.access_time_rounded,
                  label: 'Best time',
                  value: time,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const InfoBanner(
          icon: Icons.lock_outline_rounded,
          message: 'Nothing is sent until you press the button below. Your '
              'name and location are not included.',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _send,
          icon: const Icon(Icons.send_rounded),
          label: const Text('Send support request'),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Not now'),
        ),
        TextButton(
          onPressed: () => setState(() => step = 0),
          child: const Text('Change my answers'),
        ),
      ],
    );
  }

  Widget _sentView() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        const SizedBox(height: 32),
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.check_rounded, size: 48, color: scheme.primary),
        ),
        const SizedBox(height: 20),
        Text(
          'Your request is saved',
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'In this demonstration nothing was transmitted. In a real service, '
          'the team would review it and contact you the way you chose.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 28),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) =>
                    const SupportRequestScreen(role: UserRole.survivor),
              ),
            );
          },
          child: const Text('View my requests'),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
