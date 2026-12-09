import 'package:flutter/material.dart';

import '../../core/models/user_role.dart';
import '../../shared/widgets/action_tile.dart';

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
            Icons.shield_outlined,
            'Safety resources',
            'Access safety information',
            () => showInfo('Safety resources are under development.'),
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
            Icons.schedule_outlined,
            'Availability',
            'Manage service availability',
            () => showInfo('Availability module is under development.'),
          ),
        ];

      case UserRole.caseWorker:
        return [
          tile(
            Icons.folder_shared_outlined,
            'Assigned cases',
            'View case management workspace',
            () => showInfo('Case management is under development.'),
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
            'Review follow-up activities',
            () => showInfo('Follow-up module is under development.'),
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
            Icons.settings_outlined,
            'System settings',
            'Configure application settings',
            () => showInfo('System settings are under development.'),
          ),
        ];
    }
  }

  Widget servicesPage() {
    final isSurvivor = widget.role == UserRole.survivor;

    final services = isSurvivor
        ? [
            ['Health services', Icons.local_hospital_outlined],
            ['Psychosocial support', Icons.favorite_outline],
            ['Legal assistance', Icons.gavel_outlined],
            ['Shelter and protection', Icons.home_work_outlined],
          ]
        : [
            ['Service information', Icons.info_outline],
            ['Service availability', Icons.schedule_outlined],
            ['Service locations', Icons.location_on_outlined],
          ];

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          isSurvivor ? 'Support services' : 'Service directory',
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 20),
        for (final service in services)
          tile(
            service[1] as IconData,
            service[0] as String,
            'View information about this category',
            () => showInfo(
              'Service details will be implemented next.',
            ),
          ),
      ],
    );
  }

  Widget referralsPage() {
    final title = switch (widget.role) {
      UserRole.survivor => 'My referrals',
      UserRole.serviceProvider => 'Incoming referrals',
      UserRole.caseWorker => 'Referral tracking',
      UserRole.administrator => 'Referral overview',
    };

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE3EAE7)),
          ),
          child: const Column(
            children: [
              Icon(Icons.route_outlined, size: 44, color: teal),
              SizedBox(height: 12),
              Text(
                'No referral records',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Referral records will appear here after '
                'the referral module is implemented.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.blueGrey,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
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
