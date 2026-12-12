import 'package:flutter/material.dart';

import '../../../core/models/user_role.dart';
import '../../../core/theme/status_colors.dart';
import '../../../shared/widgets/app_search_field.dart';
import '../../../shared/widgets/chip_filter_bar.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_tile.dart';
import '../../../shared/widgets/status_pill.dart';
import '../data/user_repository.dart';
import '../models/user_account.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({
    super.key,
    required this.role,
  });

  final UserRole role;

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  final repository = UserRepository.instance;
  final searchController = TextEditingController();

  String selectedRole = 'All roles';
  String selectedStatus = 'All accounts';

  @override
  void initState() {
    super.initState();
    repository.addListener(_onRepositoryChanged);
  }

  @override
  void dispose() {
    repository.removeListener(_onRepositoryChanged);
    searchController.dispose();
    super.dispose();
  }

  void _onRepositoryChanged() {
    if (mounted) setState(() {});
  }

  List<UserAccount> get filteredUsers {
    final query = searchController.text.trim().toLowerCase();

    return repository.users.where((user) {
      final matchesSearch = query.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.id.toLowerCase().contains(query);

      final matchesRole =
          selectedRole == 'All roles' || user.role.label == selectedRole;

      final matchesStatus = selectedStatus == 'All accounts' ||
          (selectedStatus == 'Active' && user.isActive) ||
          (selectedStatus == 'Inactive' && !user.isActive);

      return matchesSearch && matchesRole && matchesStatus;
    }).toList();
  }

  int get activeCount => repository.users.where((user) => user.isActive).length;

  int get inactiveCount => repository.users.length - activeCount;

  void showRoleEditor(UserAccount user) {
    UserRole selected = user.role;

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final theme = Theme.of(context);

            return AlertDialog(
              title: const Text('Change account role'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<UserRole>(
                    initialValue: selected,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Account role',
                    ),
                    items: UserRole.values.map((role) {
                      return DropdownMenuItem(
                        value: role,
                        child: Text(role.label),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => selected = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This changes only the demo directory record. '
                    'It does not change sign-in permissions.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    repository.update(user.copyWith(role: selected));
                    Navigator.pop(dialogContext);
                    _showMessage('Demo account role updated.');
                  },
                  child: const Text('Save role'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void toggleAccount(UserAccount user) {
    final updated = user.copyWith(isActive: !user.isActive);
    repository.update(updated);
    _showMessage(
      updated.isActive
          ? 'Demo account marked active.'
          : 'Demo account marked inactive.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.role != UserRole.administrator) {
      return Scaffold(
        appBar: AppBar(title: const Text('User management')),
        body: const EmptyState(
          icon: Icons.lock_outline_rounded,
          title: 'Administrators only',
          message: 'This workspace is for administrators.',
        ),
      );
    }

    final users = filteredUsers;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User management'),
        actions: [
          IconButton(
            tooltip: 'Reset demo accounts',
            onPressed: () {
              repository.resetDemoData();
              searchController.clear();
              setState(() {
                selectedRole = 'All roles';
                selectedStatus = 'All accounts';
              });
              _showMessage('Demo account directory reset.');
            },
            icon: const Icon(Icons.restart_alt),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const PageHero(
              title: 'Platform accounts',
              subtitle: 'Review demo accounts, roles and account status.',
              icon: Icons.manage_accounts_outlined,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.people_outline,
                    label: 'Total',
                    value: '${repository.users.length}',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    icon: Icons.check_circle_outline,
                    label: 'Active',
                    value: '$activeCount',
                    color: StatusColors.success,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: StatTile(
                    icon: Icons.pause_circle_outline,
                    label: 'Inactive',
                    value: '$inactiveCount',
                    color: StatusColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            AppSearchField(
              controller: searchController,
              hint: 'Search name, email or account ID',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            ChipFilterBar(
              options: [
                'All roles',
                ...UserRole.values.map((role) => role.label),
              ],
              selected: selectedRole,
              onSelected: (value) => setState(() => selectedRole = value),
            ),
            const SizedBox(height: 8),
            ChipFilterBar(
              options: const ['All accounts', 'Active', 'Inactive'],
              selected: selectedStatus,
              onSelected: (value) => setState(() => selectedStatus = value),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(child: SectionHeader('Account directory')),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    '${users.length} result${users.length == 1 ? '' : 's'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            if (users.isEmpty)
              const EmptyState(
                icon: Icons.person_search_outlined,
                title: 'No accounts found',
                message: 'Try another search or filter.',
              )
            else
              ...users.map(_userCard),
            const SizedBox(height: 8),
            const InfoBanner(
              icon: Icons.info_outline_rounded,
              tone: BannerTone.warning,
              title: 'Demo only',
              message: 'These are synthetic account records. Changes exist '
                  'only in temporary app memory and reset when the app '
                  'restarts. Role and status changes do not control '
                  'authentication or backend permissions. Do not enter real '
                  'user information.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _userCard(UserAccount user) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(_roleIcon(user.role), color: scheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          user.email,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${user.id} • ${user.createdLabel}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Account actions',
                    onSelected: (action) {
                      if (action == 'role') {
                        showRoleEditor(user);
                      } else if (action == 'status') {
                        toggleAccount(user);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'role',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.badge_outlined),
                          title: Text('Change role'),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'status',
                        child: ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            user.isActive
                                ? Icons.pause_circle_outline
                                : Icons.check_circle_outline,
                          ),
                          title: Text(
                            user.isActive ? 'Mark inactive' : 'Mark active',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 8, 12),
                child: Divider(color: scheme.outlineVariant),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        user.role.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    StatusPill(
                      label: user.isActive ? 'Active' : 'Inactive',
                      color: user.isActive
                          ? StatusColors.success
                          : StatusColors.warning,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _roleIcon(UserRole role) {
    switch (role) {
      case UserRole.survivor:
        return Icons.person_outline;
      case UserRole.serviceProvider:
        return Icons.medical_services_outlined;
      case UserRole.caseWorker:
        return Icons.support_agent_outlined;
      case UserRole.administrator:
        return Icons.admin_panel_settings_outlined;
    }
  }
}
