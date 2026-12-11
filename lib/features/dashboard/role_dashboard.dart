import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../shared/widgets/action_tile.dart';
import '../services/presentation/service_directory_screen.dart';
import '../safety_resources/presentation/safety_resources_screen.dart';
import '../referrals/presentation/referral_management_screen.dart';
import '../case_management/presentation/case_management_screen.dart';
import '../follow_ups/presentation/follow_up_management_screen.dart';
import '../communication/presentation/communication_screen.dart';
import '../notifications/presentation/notification_screen.dart';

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

  static const teal = Color(0xFF176B67);
  static const ink = Color(0xFF173A38);

  void showInfo(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void openCaseManagement() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CaseManagementScreen(role: widget.role),
      ),
    );
  }

  void openFollowUps() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FollowUpManagementScreen(role: widget.role),
      ),
    );
  }

  void openNotificationCenter() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationScreen(role: widget.role),
      ),
    );
  }

  void openCommunicationCenter() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CommunicationScreen(role: widget.role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      homePage(),
      servicesPage(),
      referralsPage(),
      profilePage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SAFE-LINK',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: widget.onSignOut,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined),
            label: 'Referrals',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Welcome, ${widget.role.label}',
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.role.description,
          style: const TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFE5F1EF),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                color: teal,
                size: 32,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.role.dashboardTitle,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const Text(
          'Quick actions',
          style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        tile(
          Icons.notifications_active_outlined,
          'Notification Center',
          'View updates and manage notification preferences',
          openNotificationCenter,
        ),
        tile(
          Icons.forum_outlined,
          'Communication Center',
          'View conversations and demonstration messages',
          openCommunicationCenter,
        ),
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
            () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const SafetyResourcesScreen(),
                ),
              );
            },
          ),
        ];

      case UserRole.serviceProvider:
        return [
          tile(
            Icons.medical_services_outlined,
            'Manage services',
            'Review your service information',
            () => setState(() => selectedIndex = 1),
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
            () => showInfo('Availability module is under development.'),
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
        ];

      case UserRole.administrator:
        return [
          tile(
            Icons.people_outline,
            'User management',
            'Manage platform users',
            () => showInfo('User management is under development.'),
          ),
          tile(
            Icons.analytics_outlined,
            'System overview',
            'View platform information',
            () => showInfo('Analytics are under development.'),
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
            () => showInfo('System settings are under development.'),
          ),
        ];
    }
  }

  Widget servicesPage() {
    return ServiceDirectoryScreen(role: widget.role);
  }

  Widget referralsPage() {
    return ReferralManagementScreen(role: widget.role);
  }

  Widget profilePage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'My profile',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 24),
        const CircleAvatar(
          radius: 36,
          backgroundColor: Color(0xFFE5F1EF),
          child: Icon(Icons.person_outline, size: 38, color: teal),
        ),
        const SizedBox(height: 14),
        Text(
          widget.role.label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 19,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Demonstration account',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.blueGrey),
        ),
        const SizedBox(height: 24),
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
          () => showInfo('Accessibility settings are under development.'),
        ),
        tile(
          Icons.privacy_tip_outlined,
          'Privacy',
          'Review privacy information',
          () => showInfo('Privacy settings are under development.'),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: widget.onSignOut,
          icon: const Icon(Icons.logout),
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
    return ActionTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );
  }
}
