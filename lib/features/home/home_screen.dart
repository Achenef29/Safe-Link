import 'package:flutter/material.dart';

import '../../shared/widgets/action_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Link',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            tooltip: 'Quick exit',
            onPressed: () {
              // Prototype only. A production panic-exit must be threat-modelled
              // and tested with survivors before implementation.
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Quick exit is not configured yet.')),
              );
            },
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Welcome',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF173A38),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Access the services and information available to you.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFF60716E),
                  ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFE5F1EF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                children: [
                  Icon(Icons.shield_outlined,
                      size: 30, color: Color(0xFF176B67)),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Your privacy matters. Only share information when you feel safe.',
                      style: TextStyle(
                        height: 1.4,
                        color: Color(0xFF234B47),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            Text(
              'Services',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            ActionTile(
              icon: Icons.route_outlined,
              title: 'My referrals',
              subtitle: 'View the status of your referrals',
              onTap: () => _showComingSoon(context),
            ),
            ActionTile(
              icon: Icons.location_on_outlined,
              title: 'Service directory',
              subtitle: 'Find nearby health, support and legal services',
              onTap: () => _showComingSoon(context),
            ),
            ActionTile(
              icon: Icons.support_agent_outlined,
              title: 'Get support',
              subtitle: 'See available ways to contact support services',
              onTap: () => _showComingSoon(context),
            ),
            ActionTile(
              icon: Icons.settings_outlined,
              title: 'Settings',
              subtitle: 'Language, accessibility and app preferences',
              onTap: () => _showComingSoon(context),
            ),
            const SizedBox(height: 18),
            Text(
              'Prototype build • No real case data should be entered',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.blueGrey,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This module will be implemented in the next milestone.'),
      ),
    );
  }
}
