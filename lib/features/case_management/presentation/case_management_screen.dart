import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../data/demo_cases.dart';
import '../models/case_record.dart';

class CaseManagementScreen extends StatefulWidget {
  const CaseManagementScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<CaseManagementScreen> createState() => _CaseManagementScreenState();
}

class _CaseManagementScreenState extends State<CaseManagementScreen> {
  static const teal = Color(0xFF176B67);
  static const ink = Color(0xFF173A38);
  static const mist = Color(0xFFE8F3F1);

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

  @override
  Widget build(BuildContext context) {
    final items = visibleCases;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9F8),
      appBar: AppBar(
        title: const Text(
          'Case management',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        backgroundColor: Colors.white,
        foregroundColor: ink,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            _hero(),
            const SizedBox(height: 18),
            if (isWorker || isAdmin) _overview(),
            if (isWorker || isAdmin) const SizedBox(height: 18),
            _notice(),
            const SizedBox(height: 20),
            Text(
              isSurvivor
                  ? 'Your case progress'
                  : isProvider
                      ? 'Related case information'
                      : 'Case workspace',
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 12),
            if (!isSurvivor) ...[
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search cases or support areas',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<CaseStatus?>(
                initialValue: selectedStatus,
                decoration: InputDecoration(
                  labelText: 'Filter by status',
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: [
                  const DropdownMenuItem<CaseStatus?>(
                    value: null,
                    child: Text('All statuses'),
                  ),
                  ...CaseStatus.values.map(
                    (status) => DropdownMenuItem<CaseStatus?>(
                      value: status,
                      child: Text(status.label),
                    ),
                  ),
                ],
                onChanged: (value) => setState(() => selectedStatus = value),
              ),
              const SizedBox(height: 14),
            ],
            if (items.isEmpty) _emptyState() else ...items.map(_caseCard),
            if (isWorker)
              const Text(
                'Updates are temporary and local to this screen. '
                'A secure backend and role-based authorization are required '
                'before real-world use.',
                style: TextStyle(color: Colors.blueGrey, fontSize: 12),
              ),
          ],
        ),
      ),
    );
  }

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

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF176B67), Color(0xFF2D8980)],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white, height: 1.4),
                ),
                const SizedBox(height: 12),
                const Text(
                  'SAFE-LINK  •  DEMO WORKSPACE',
                  style: TextStyle(
                    color: Color(0xFFD5EFEB),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const CircleAvatar(
            radius: 29,
            backgroundColor: Color(0x33FFFFFF),
            child: Icon(
              Icons.folder_shared_outlined,
              color: Colors.white,
              size: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _overview() {
    final active =
        cases.where((item) => item.status != CaseStatus.closed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CASE OVERVIEW',
          style: TextStyle(
            fontSize: 12,
            letterSpacing: 1,
            fontWeight: FontWeight.w800,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _stat('Total', '${cases.length}', Icons.folder)),
            const SizedBox(width: 9),
            Expanded(child: _stat('Active', '$active', Icons.autorenew)),
            const SizedBox(width: 9),
            Expanded(
              child: _stat(
                'Follow-up',
                '${countStatus(CaseStatus.followUp)}',
                Icons.event_note,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stat(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6EEEC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: teal, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }

  Widget _notice() {
    final message = isSurvivor
        ? 'This is a limited demonstration view. Your real case information is not connected.'
        : isProvider
            ? 'Only limited synthetic referral-related information is shown.'
            : isWorker
                ? 'Use synthetic records only. Updates are not transmitted or saved.'
                : 'Overview figures are based on synthetic demonstration records.';

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: mist,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: teal, size: 19),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: ink, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _caseCard(CaseRecord item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6EEEC)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: mist,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(Icons.folder_outlined, color: teal),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.supportArea,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: ink,
                      ),
                    ),
                    Text(
                      '${item.id} • Opened ${item.openedAt}',
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              _pill(item.status.label, _statusColor(item.status)),
            ],
          ),
          const SizedBox(height: 14),
          if (!isProvider)
            Text(
              item.summary,
              style: const TextStyle(
                color: Colors.blueGrey,
                fontSize: 13,
                height: 1.45,
              ),
            ),
          if (!isSurvivor) ...[
            const SizedBox(height: 12),
            _detailRow('Assigned team', item.assignedTeam),
          ],
          const SizedBox(height: 9),
          _detailRow('Next follow-up', item.nextFollowUp),
          if (!isSurvivor && !isProvider) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.flag_outlined,
                    size: 16, color: Colors.blueGrey),
                const SizedBox(width: 7),
                const Text(
                  'Priority',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
                const Spacer(),
                _pill(
                  item.priority.label,
                  item.priority == CasePriority.urgent
                      ? const Color(0xFFB54735)
                      : item.priority == CasePriority.elevated
                          ? const Color(0xFF9A6A18)
                          : teal,
                ),
              ],
            ),
          ],
          if (isSurvivor) ...[
            const SizedBox(height: 16),
            _progress(item.status),
          ],
          if (isWorker) ...[
            const Divider(height: 25),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editStatus(item),
                    icon: const Icon(Icons.sync_alt, size: 17),
                    label: const Text('Update status'),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _editPriority(item),
                    icon: const Icon(Icons.flag_outlined, size: 17),
                    label: const Text('Priority'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Row(
      children: [
        const Icon(Icons.event_available_outlined,
            size: 16, color: Colors.blueGrey),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: ink,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _pill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Color _statusColor(CaseStatus status) => switch (status) {
        CaseStatus.open => const Color(0xFF64748B),
        CaseStatus.underReview => const Color(0xFF9A6A18),
        CaseStatus.supportActive => teal,
        CaseStatus.followUp => const Color(0xFF3567A5),
        CaseStatus.closed => const Color(0xFF47805C),
      };

  Widget _progress(CaseStatus status) {
    const steps = CaseStatus.values;
    final current = steps.indexOf(status);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PROGRESS',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
            color: Colors.blueGrey,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: List.generate(
            steps.length,
            (index) => Expanded(
              child: Container(
                height: 5,
                margin: EdgeInsets.only(
                  right: index == steps.length - 1 ? 0 : 5,
                ),
                decoration: BoxDecoration(
                  color: index <= current ? teal : const Color(0xFFE5ECEA),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Current stage: ${status.label}',
          style: const TextStyle(fontSize: 11, color: Colors.blueGrey),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return const Padding(
      padding: EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(Icons.search_off_outlined, size: 34, color: Colors.blueGrey),
          SizedBox(height: 8),
          Text(
            'No matching cases',
            style: TextStyle(fontWeight: FontWeight.w700, color: ink),
          ),
          Text(
            'Try changing your search or status filter.',
            style: TextStyle(color: Colors.blueGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Future<void> _editStatus(CaseRecord item) async {
    final selected = await showModalBottomSheet<CaseStatus>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Update case status',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
            ),
            ...CaseStatus.values.map(
              (status) => ListTile(
                title: Text(status.label),
                leading: Icon(
                  status == item.status
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: teal,
                ),
                onTap: () => Navigator.pop(context, status),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      _updateCase(item, item.copyWith(status: selected));
    }
  }

  Future<void> _editPriority(CaseRecord item) async {
    final selected = await showModalBottomSheet<CasePriority>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Set case priority',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
              ),
            ),
            ...CasePriority.values.map(
              (priority) => ListTile(
                title: Text(priority.label),
                leading: Icon(
                  priority == item.priority
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: teal,
                ),
                onTap: () => Navigator.pop(context, priority),
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      _updateCase(item, item.copyWith(priority: selected));
    }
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
