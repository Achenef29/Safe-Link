import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../shared/widgets/brand_mark.dart';
import '../../shared/widgets/feature_card.dart';
import '../../shared/widgets/hero_header.dart';
import '../../shared/widgets/info_banner.dart';
import '../../shared/widgets/quick_exit_button.dart';
import '../../shared/widgets/section_header.dart';
import '../case_management/presentation/case_management_screen.dart';
import '../communication/presentation/communication_screen.dart';
import '../follow_ups/presentation/follow_up_management_screen.dart';
import '../notifications/presentation/notification_screen.dart';
import '../referrals/presentation/referral_management_screen.dart';
import '../safety_resources/presentation/safety_resources_screen.dart';
import '../services/presentation/service_directory_screen.dart';
import '../services/presentation/service_management_screen.dart';
import '../support_requests/presentation/support_request_screen.dart';
import '../user_management/presentation/user_management_screen.dart';
import '../administration/presentation/system_settings_screen.dart';
import '../analytics/presentation/system_overview_screen.dart';
import '../settings/presentation/accessibility_screen.dart';
import '../settings/presentation/privacy_screen.dart';

class RoleDashboard extends StatefulWidget {
  const RoleDashboard({
    super.key,
    required this.role,
    required this.onSignOut,
  });

  final UserRole role;
  final VoidCallback onSignOut;

  @override
  State<RoleDashboard> createState() => _RoleDashboardState();
}

class _RoleDashboardState extends State<RoleDashboard> {
  int selectedIndex = 0;

  void showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void _push(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void openCaseManagement() => _push(CaseManagementScreen(role: widget.role));
  void openSupportRequests() => _push(SupportRequestScreen(role: widget.role));
  void openFollowUps() => _push(FollowUpManagementScreen(role: widget.role));
  void openServiceManagement() =>
      _push(ServiceManagementScreen(role: widget.role));
  void openNotificationCenter() => _push(NotificationScreen(role: widget.role));
  void openCommunicationCenter() =>
      _push(CommunicationScreen(role: widget.role));
  void openSystemOverview() => _push(SystemOverviewScreen(role: widget.role));

  void openUserManagement() => _push(UserManagementScreen(role: widget.role));
  void openSafetyResources() => _push(const SafetyResourcesScreen());

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      ServiceDirectoryScreen(role: widget.role),
      ReferralManagementScreen(role: widget.role),
      profilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            BrandMark(size: 34),
            SizedBox(width: 10),
            Text('SAFE-LINK'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: openNotificationCenter,
            icon: const Icon(Icons.notifications_outlined),
          ),
          if (widget.role == UserRole.survivor)
            QuickExitButton(onExit: widget.onSignOut)
          else
            const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(index: selectedIndex, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            selectedIcon: Icon(Icons.medical_services_rounded),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            selectedIcon: Icon(Icons.route_rounded),
            label: 'Referrals',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        HeroHeader(
          roleLabel: widget.role.label,
          description: widget.role.description,
          highlight: widget.role.dashboardTitle,
        ),
        const SizedBox(height: 20),
        if (widget.role == UserRole.survivor) ...[
          InfoBanner(
            icon: Icons.health_and_safety_outlined,
            tone: BannerTone.urgent,
            title: 'Need help right now?',
            message: 'Open safety resources',
            onTap: openSafetyResources,
          ),
          const SizedBox(height: 20),
        ],
        const SectionHeader('Quick access'),
        Row(
          children: [
            Expanded(
              child: QuickTile(
                icon: Icons.notifications_active_outlined,
                label: 'Notifications',
                onTap: openNotificationCenter,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickTile(
                icon: Icons.forum_outlined,
                label: 'Messages',
                onTap: openCommunicationCenter,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const SectionHeader('Your tools'),
        ...homeActions(),
      ],
    );
  }

  List<Widget> homeActions() {
    switch (widget.role) {
      case UserRole.survivor:
        return [
          tile(
            Icons.search,
            'Find support services',
            'Explore available support options',
            () => setState(() => selectedIndex = 1),
          ),
          tile(
            Icons.route_outlined,
            'My referrals',
            'View referral information',
            () => setState(() => selectedIndex = 2),
          ),
          tile(
            Icons.folder_shared_outlined,
            'My case progress',
            'View your support journey',
            openCaseManagement,
          ),
          tile(
            Icons.event_available_outlined,
            'My appointments',
            'View your follow-up schedule',
            openFollowUps,
          ),
          tile(
            Icons.shield_outlined,
            'Safety resources',
            'Access safety information',
            openSafetyResources,
          ),
          tile(
            Icons.support_agent_outlined,
            'Request support',
            'Ask for assistance and track your request',
            openSupportRequests,
          ),
        ];

      case UserRole.serviceProvider:
        return [
          tile(
            Icons.medical_services_outlined,
            'Manage services',
            'Review your service information',
            openServiceManagement,
          ),
          tile(
            Icons.assignment_outlined,
            'Referral requests',
            'Review incoming referrals',
            () => setState(() => selectedIndex = 2),
          ),
          tile(
            Icons.folder_outlined,
            'Related case information',
            'View limited demo case details',
            openCaseManagement,
          ),
          tile(
            Icons.schedule_outlined,
            'Availability',
            'Manage service availability',
            openServiceManagement,
          ),
          tile(
            Icons.event_note_outlined,
            'Follow-up appointments',
            'Review appointments assigned to your team',
            openFollowUps,
          ),
        ];

      case UserRole.caseWorker:
        return [
          tile(
            Icons.folder_shared_outlined,
            'Assigned cases',
            'View case management workspace',
            openCaseManagement,
          ),
          tile(
            Icons.route_outlined,
            'Referral tracking',
            'Monitor referral progress',
            () => setState(() => selectedIndex = 2),
          ),
          tile(
            Icons.event_note_outlined,
            'Follow-ups',
            'Schedule and manage follow-up activities',
            openFollowUps,
          ),
          tile(
            Icons.inbox_outlined,
            'Support requests',
            'Review incoming requests and coordinate assistance',
            openSupportRequests,
          ),
        ];

      case UserRole.administrator:
        return [
          tile(
            Icons.people_outline,
            'User management',
            'Search accounts, review roles and manage demo account status',
            openUserManagement,
          ),
          tile(
            Icons.analytics_outlined,
            'System overview',
            'View platform information',
            openSystemOverview,
          ),
          tile(
            Icons.verified_user_outlined,
            'Service verification',
            'Review provider service listings',
            openServiceManagement,
          ),
          tile(
            Icons.folder_copy_outlined,
            'Case activity',
            'Review demonstration case summaries',
            openCaseManagement,
          ),
          tile(
            Icons.event_available_outlined,
            'Follow-up overview',
            'Review demonstration appointment activity',
            openFollowUps,
          ),
          tile(
            Icons.settings_outlined,
            'System settings',
            'Configure application settings',
            () => _push(const SystemSettingsScreen()),
          ),
        ];
    }
  }

  Widget profilePage() {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(
                    Icons.person_outline_rounded,
                    size: 40,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(widget.role.label, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                const Chip(
                  avatar: Icon(Icons.science_outlined, size: 18),
                  label: Text('Demonstration account'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader('Settings'),
        tile(
          Icons.language_outlined,
          'Language preferences',
          'Manage preferred language',
          () => showInfo('Language settings are under development.'),
        ),
        tile(
          Icons.accessibility_outlined,
          'Accessibility',
          'Accessibility preferences',
          () => _push(const AccessibilityScreen()),
        ),
        tile(
          Icons.privacy_tip_outlined,
          'Privacy',
          'Review privacy information',
          () => _push(const PrivacyScreen()),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: widget.onSignOut,
          style: OutlinedButton.styleFrom(foregroundColor: scheme.error),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Sign out'),
        ),
      ],
    );
  }

  Widget tile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return FeatureCard(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );
  }
}
