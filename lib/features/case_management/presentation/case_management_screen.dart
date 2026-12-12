import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/app_search_field.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/detail_row.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/demo_cases.dart';
import '../models/case_record.dart';

class CaseManagementScreen extends StatefulWidget {
  const CaseManagementScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<CaseManagementScreen> createState() => _CaseManagementScreenState();
}

class _CaseManagementScreenState extends State<CaseManagementScreen> {
  late List<CaseRecord> cases;
  final searchController = TextEditingController();
  CaseStatus? selectedStatus;

  bool get isSurvivor => widget.role == UserRole.survivor;
  bool get isProvider => widget.role == UserRole.serviceProvider;
  bool get isWorker => widget.role == UserRole.caseWorker;
  bool get isAdmin => widget.role == UserRole.administrator;

  @override
  void initState() {
    super.initState();
    cases = List.of(demoCases);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<CaseRecord> get visibleCases {
    Iterable<CaseRecord> result = cases;

    if (isSurvivor) {
      result = result.take(1);
    } else if (isProvider) {
      result = result.where(
        (item) => item.id == 'CASE-001' || item.id == 'CASE-003',
      );
    }

    if (selectedStatus != null) {
      result = result.where((item) => item.status == selectedStatus);
    }

    final query = searchController.text.trim().toLowerCase();

    if (query.isNotEmpty) {
      result = result.where(
        (item) =>
            item.id.toLowerCase().contains(query) ||
            item.supportArea.toLowerCase().contains(query) ||
            item.status.label.toLowerCase().contains(query),
      );
    }

    return result.toList();
  }

  int countStatus(CaseStatus status) =>
      cases.where((item) => item.status == status).length;

  Color _statusColor(CaseStatus status) => switch (status) {
        CaseStatus.open => StatusColors.neutral,
        CaseStatus.underReview => StatusColors.warning,
        CaseStatus.supportActive => AppColors.teal,
        CaseStatus.followUp => StatusColors.info,
        CaseStatus.closed => StatusColors.success,
      };

  Color _priorityColor(CasePriority priority) => switch (priority) {
        CasePriority.routine => AppColors.teal,
        CasePriority.elevated => StatusColors.warning,
        CasePriority.urgent => StatusColors.danger,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = visibleCases;

    return Scaffold(
      appBar: AppBar(title: const Text('Case management')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _hero(),
            const SizedBox(height: 20),
            if (isWorker || isAdmin) ...[
              _overview(),
              const SizedBox(height: 20),
            ],
            InfoBanner(
              icon: Icons.info_outline_rounded,
              message: _noticeText,
            ),
            const SizedBox(height: 24),
            SectionHeader(
              isSurvivor
                  ? 'Your case progress'
                  : isProvider
                      ? 'Related case information'
                      : 'Case workspace',
            ),
            if (!isSurvivor) ...[
              AppSearchField(
                controller: searchController,
                hint: 'Search cases or support areas',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              ChipFilterBar(
                options: ['All', ...CaseStatus.values.map((s) => s.label)],
                selected: selectedStatus?.label ?? 'All',
                onSelected: (label) {
                  setState(() {
                    selectedStatus = label == 'All'
                        ? null
                        : CaseStatus.values
                            .firstWhere((status) => status.label == label);
                  });
                },
              ),
              const SizedBox(height: 16),
            ],
            if (items.isEmpty)
              const EmptyState(
                title: 'No matching cases',
                message: 'Try changing your search or status filter.',
              )
            else
              ...items.map(_caseCard),
            if (isWorker)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Updates are temporary and local to this screen. '
                  'A secure backend and role-based authorization are required '
                  'before real-world use.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String get _noticeText => isSurvivor
      ? 'This is a limited demonstration view. Your real case information is not connected.'
      : isProvider
          ? 'Only limited synthetic referral-related information is shown.'
          : isWorker
              ? 'Use synthetic records only. Updates are not transmitted or saved.'
              : 'Overview figures are based on synthetic demonstration records.';

  Widget _hero() {
    final title = isSurvivor
        ? 'Your support journey'
        : isProvider
            ? 'Coordinated support'
            : isWorker
                ? 'Assigned case workspace'
                : 'Platform case activity';

    final subtitle = isSurvivor
        ? 'Follow the progress of your demonstration support plan.'
        : isProvider
            ? 'View limited information linked to demo referrals.'
            : isWorker
                ? 'Review case progress and follow-up visibility.'
                : 'Monitor case workflow across the demo platform.';

    return PageHero(
      title: title,
      subtitle: subtitle,
      icon: Icons.folder_shared_outlined,
    );
  }

  Widget _overview() {
    final active =
        cases.where((item) => item.status != CaseStatus.closed).length;

    return Row(
      children: [
        Expanded(
          child: StatTile(
            icon: Icons.folder_outlined,
            label: 'Total',
            value: '${cases.length}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            icon: Icons.autorenew_rounded,
            label: 'Active',
            value: '$active',
            color: StatusColors.info,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: StatTile(
            icon: Icons.event_note_outlined,
            label: 'Follow-up',
            value: '${countStatus(CaseStatus.followUp)}',
            color: StatusColors.warning,
          ),
        ),
      ],
    );
  }

  Widget _caseCard(CaseRecord item) {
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
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.folder_outlined, color: scheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.supportArea,
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          '${item.id} • Opened ${item.openedAt}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    label: item.status.label,
                    color: _statusColor(item.status),
                  ),
                ],
              ),
              if (!isProvider) ...[
                const SizedBox(height: 14),
                Text(
                  item.summary,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
              const SizedBox(height: 6),
              if (!isSurvivor)
                DetailRow(
                  icon: Icons.groups_outlined,
                  label: 'Assigned team',
                  value: item.assignedTeam,
                ),
              DetailRow(
                icon: Icons.event_available_outlined,
                label: 'Next follow-up',
                value: item.nextFollowUp,
              ),
              if (!isSurvivor && !isProvider)
                DetailRow(
                  icon: Icons.flag_outlined,
                  label: 'Priority',
                  trailing: StatusPill(
                    label: item.priority.label,
                    color: _priorityColor(item.priority),
                  ),
                ),
              if (isSurvivor) ...[
                const SizedBox(height: 18),
                _progress(item.status),
              ],
              if (isWorker) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Divider(),
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editStatus(item),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.sync_alt, size: 18),
                        label: const Text('Status'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _editPriority(item),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.flag_outlined, size: 18),
                        label: const Text('Priority'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _progress(CaseStatus status) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const steps = CaseStatus.values;
    final current = steps.indexOf(status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(steps.length, (index) {
            return Expanded(
              child: Container(
                height: 6,
                margin: EdgeInsets.only(
                  right: index == steps.length - 1 ? 0 : 5,
                ),
                decoration: BoxDecoration(
                  color: index <= current
                      ? scheme.primary
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          'Stage ${current + 1} of ${steps.length}: ${status.label}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Future<void> _editStatus(CaseRecord item) async {
    final selected = await _pickOption<CaseStatus>(
      title: 'Update case status',
      values: CaseStatus.values,
      current: item.status,
      labelOf: (status) => status.label,
    );

    if (selected != null) {
      _updateCase(item, item.copyWith(status: selected));
    }
  }

  Future<void> _editPriority(CaseRecord item) async {
    final selected = await _pickOption<CasePriority>(
      title: 'Set case priority',
      values: CasePriority.values,
      current: item.priority,
      labelOf: (priority) => priority.label,
    );

    if (selected != null) {
      _updateCase(item, item.copyWith(priority: selected));
    }
  }

  Future<T?> _pickOption<T>({
    required String title,
    required List<T> values,
    required T current,
    required String Function(T) labelOf,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(title, style: theme.textTheme.titleLarge),
                ),
              ),
              ...values.map(
                (value) => ListTile(
                  selected: value == current,
                  title: Text(labelOf(value)),
                  leading: Icon(
                    value == current
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                  ),
                  onTap: () => Navigator.pop(sheetContext, value),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _updateCase(CaseRecord original, CaseRecord updated) {
    setState(() {
      final index = cases.indexWhere((item) => item.id == original.id);
      if (index != -1) cases[index] = updated;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Demo case updated locally. Changes are not saved.'),
      ),
    );
  }
}
