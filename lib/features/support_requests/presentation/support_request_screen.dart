import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/detail_row.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/support_request_repository.dart';
import '../models/support_request.dart';

class SupportRequestScreen extends StatefulWidget {
  const SupportRequestScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<SupportRequestScreen> createState() => _SupportRequestScreenState();
}

class _SupportRequestScreenState extends State<SupportRequestScreen> {
  final repository = SupportRequestRepository.instance;

  bool get isSurvivor => widget.role == UserRole.survivor;
  bool get isWorker => widget.role == UserRole.caseWorker;

  @override
  void initState() {
    super.initState();
    repository.addListener(refresh);
  }

  @override
  void dispose() {
    repository.removeListener(refresh);
    super.dispose();
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  List<SupportRequest> get visibleRequests => repository.requests;

  /// Dialog fields can still be animating out when the dialog future
  /// completes, so controllers are disposed a moment later.
  void _disposeLater(TextEditingController controller) {
    Future<void>.delayed(const Duration(milliseconds: 500), controller.dispose);
  }

  Color statusColor(SupportRequestStatus status) => switch (status) {
        SupportRequestStatus.pending => StatusColors.warning,
        SupportRequestStatus.underReview => StatusColors.neutral,
        SupportRequestStatus.accepted => StatusColors.info,
        SupportRequestStatus.inProgress => AppColors.teal,
        SupportRequestStatus.completed => StatusColors.success,
        SupportRequestStatus.declined => StatusColors.danger,
      };

  Color priorityColor(SupportRequestPriority priority) => switch (priority) {
        SupportRequestPriority.routine => AppColors.teal,
        SupportRequestPriority.elevated => StatusColors.warning,
        SupportRequestPriority.urgent => StatusColors.danger,
      };

  Future<void> openRequestForm() async {
    final formKey = GlobalKey<FormState>();
    final descriptionController = TextEditingController();
    String category = 'Health and wellbeing';
    String contact = 'In-app communication';
    String time = 'Any suitable time';

    final result = await showDialog<SupportRequest>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final theme = Theme.of(context);

          return AlertDialog(
            title: const Text('Request support'),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 4),
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Support category',
                        ),
                        items: const [
                          'Health and wellbeing',
                          'Psychosocial support',
                          'Legal information',
                          'Shelter information',
                          'Protection services',
                          'Other support',
                        ]
                            .map((item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: descriptionController,
                        maxLines: 4,
                        maxLength: 500,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'What support would be helpful?',
                          hintText: 'Share only what is necessary.',
                          alignLabelWithHint: true,
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a brief description.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: contact,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Preferred contact method',
                        ),
                        items: const [
                          'In-app communication',
                          'Phone call',
                          'Text message',
                          'No contact preference',
                        ]
                            .map((item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => contact = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: time,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Preferred contact time',
                        ),
                        items: const [
                          'Any suitable time',
                          'Morning',
                          'Afternoon',
                          'Evening',
                        ]
                            .map((item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item),
                                ))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => time = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'For this demonstration, information stays in local '
                        'temporary app memory. Do not enter real personal or '
                        'sensitive information.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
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
                  if (!formKey.currentState!.validate()) return;

                  final now = DateTime.now();
                  final request = SupportRequest(
                    id: 'REQ-${now.microsecondsSinceEpoch}',
                    supportCategory: category,
                    description: descriptionController.text.trim(),
                    preferredContact: contact,
                    preferredTime: time,
                    createdAt: '${now.day.toString().padLeft(2, '0')}/'
                        '${now.month.toString().padLeft(2, '0')}/'
                        '${now.year}',
                    status: SupportRequestStatus.pending,
                    priority: SupportRequestPriority.routine,
                    assignedTeam: 'Not yet assigned',
                  );
                  Navigator.pop(dialogContext, request);
                },
                child: const Text('Submit request'),
              ),
            ],
          );
        },
      ),
    );

    _disposeLater(descriptionController);

    if (result != null && mounted) {
      repository.add(result);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Demo request added. No real request was transmitted.'),
        ),
      );
    }
  }

  Future<void> editRequest(SupportRequest request) async {
    var status = request.status;
    var priority = request.priority;
    final teamController = TextEditingController(
      text: request.assignedTeam == 'Not yet assigned'
          ? ''
          : request.assignedTeam,
    );

    final updated = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Review support request'),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 4),
                  DropdownButtonFormField<SupportRequestStatus>(
                    initialValue: status,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status'),
                    items: SupportRequestStatus.values
                        .map((value) => DropdownMenuItem(
                              value: value,
                              child: Text(value.label),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => status = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<SupportRequestPriority>(
                    initialValue: priority,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Priority'),
                    items: SupportRequestPriority.values
                        .map((value) => DropdownMenuItem(
                              value: value,
                              child: Text(value.label),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => priority = value);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: teamController,
                    decoration: const InputDecoration(
                      labelText: 'Assigned demo team',
                      hintText: 'e.g. Demo Support Team A',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save changes'),
            ),
          ],
        ),
      ),
    );

    if (updated == true) {
      repository.update(
        request.copyWith(
          status: status,
          priority: priority,
          assignedTeam: teamController.text.trim().isEmpty
              ? 'Not yet assigned'
              : teamController.text.trim(),
        ),
      );
    }
    _disposeLater(teamController);
  }

  @override
  Widget build(BuildContext context) {
    final requests = visibleRequests;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isSurvivor ? 'My support requests' : 'Support request workspace',
        ),
      ),
      floatingActionButton: isSurvivor
          ? FloatingActionButton.extended(
              onPressed: openRequestForm,
              icon: const Icon(Icons.add),
              label: const Text('Request support'),
            )
          : null,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            PageHero(
              title: isSurvivor
                  ? 'Ask for the support you need'
                  : 'Review and coordinate support',
              subtitle: isSurvivor
                  ? 'You choose what information to share.'
                  : 'Review requests and coordinate demo assignments.',
              icon: Icons.support_agent,
            ),
            if (isWorker) ...[
              const SizedBox(height: 16),
              _overview(requests),
            ],
            const SizedBox(height: 24),
            SectionHeader(isSurvivor ? 'Your requests' : 'Incoming requests'),
            if (requests.isEmpty)
              EmptyState(
                icon: Icons.inbox_outlined,
                title: isSurvivor ? 'No requests yet' : 'Nothing to review',
                message: isSurvivor
                    ? 'You have not submitted a request yet.'
                    : 'There are no support requests to review.',
              )
            else
              ...requests.map(_requestCard),
            const SizedBox(height: 8),
            const InfoBanner(
              icon: Icons.info_outline_rounded,
              tone: BannerTone.warning,
              message: 'Demonstration only: requests are held in temporary '
                  'local memory and disappear when the app process restarts. '
                  'This is not a secure or confidential production service.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _overview(List<SupportRequest> requests) {
    final pending = requests
        .where((item) => item.status == SupportRequestStatus.pending)
        .length;
    final active = requests
        .where((item) =>
            item.status == SupportRequestStatus.accepted ||
            item.status == SupportRequestStatus.inProgress)
        .length;

    return Row(
      children: [
        Expanded(
          child: StatTile(
            icon: Icons.inbox_outlined,
            label: 'Total',
            value: '${requests.length}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            icon: Icons.hourglass_top_rounded,
            label: 'Pending',
            value: '$pending',
            color: StatusColors.warning,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            icon: Icons.sync_rounded,
            label: 'Active',
            value: '$active',
            color: StatusColors.info,
          ),
        ),
      ],
    );
  }

  Widget _requestCard(SupportRequest request) {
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
                  Expanded(
                    child: Text(
                      request.supportCategory,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    label: request.status.label,
                    color: statusColor(request.status),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                request.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Divider(),
              ),
              DetailRow(
                icon: Icons.confirmation_number_outlined,
                label: 'Reference',
                value: request.id,
              ),
              DetailRow(
                icon: Icons.calendar_today_outlined,
                label: 'Submitted',
                value: request.createdAt,
              ),
              DetailRow(
                icon: Icons.phone_in_talk_outlined,
                label: 'Contact',
                value: request.preferredContact,
              ),
              DetailRow(
                icon: Icons.schedule_outlined,
                label: 'Time',
                value: request.preferredTime,
              ),
              DetailRow(
                icon: Icons.flag_outlined,
                label: 'Priority',
                trailing: StatusPill(
                  label: request.priority.label,
                  color: priorityColor(request.priority),
                ),
              ),
              DetailRow(
                icon: Icons.groups_outlined,
                label: 'Team',
                value: request.assignedTeam,
              ),
              if (isWorker) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => editRequest(request),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Review and update'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
