import 'package:flutter/material.dart';

import '../../../shared/widgets/detail_row.dart';
import '../../../shared/widgets/feature_card.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../services/data/service_repository.dart';
import '../../settings/presentation/accessibility_screen.dart';
import '../../user_management/data/user_repository.dart';

class SystemSettingsScreen extends StatelessWidget {
  const SystemSettingsScreen({super.key});

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('System settings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const PageHero(
              title: 'Configuration',
              subtitle: 'Manage demonstration data and review what a '
                  'production system still needs.',
              icon: Icons.settings_outlined,
            ),
            const SizedBox(height: 24),
            const SectionHeader('Demonstration data'),
            FeatureCard(
              icon: Icons.medical_services_outlined,
              title: 'Reset service listings',
              subtitle: 'Restore the original demo services',
              onTap: () async {
                final ok = await _confirm(
                  context,
                  title: 'Reset service listings?',
                  message: 'Edits and verification changes will be lost.',
                  action: 'Reset',
                );
                if (ok && context.mounted) {
                  ServiceRepository.instance.resetDemoData();
                  _snack(context, 'Service listings reset.');
                }
              },
            ),
            FeatureCard(
              icon: Icons.people_outline,
              title: 'Reset user accounts',
              subtitle: 'Restore the original demo accounts',
              onTap: () async {
                final ok = await _confirm(
                  context,
                  title: 'Reset user accounts?',
                  message: 'Role and status changes will be lost.',
                  action: 'Reset',
                );
                if (ok && context.mounted) {
                  UserRepository.instance.resetDemoData();
                  _snack(context, 'User accounts reset.');
                }
              },
            ),
            const SizedBox(height: 12),
            const SectionHeader('Display'),
            FeatureCard(
              icon: Icons.accessibility_new_rounded,
              title: 'Accessibility and display',
              subtitle: 'Theme and text size',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const AccessibilityScreen(),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            const SectionHeader('Before real-world use'),
            const InfoBanner(
              icon: Icons.security_outlined,
              tone: BannerTone.warning,
              title: 'This is a prototype',
              message: 'Secure authentication, server-side role permissions, '
                  'encrypted storage, audit logging and a security review '
                  'with survivor-safety experts are required before any '
                  'real case data is used.',
            ),
            const SizedBox(height: 24),
            const SectionHeader('About'),
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                child: Column(
                  children: [
                    const DetailRow(
                      icon: Icons.tag_outlined,
                      label: 'Version',
                      value: '0.1.0+1',
                    ),
                    const DetailRow(
                      icon: Icons.science_outlined,
                      label: 'Build',
                      value: 'Prototype',
                    ),
                    DetailRow(
                      icon: Icons.storage_outlined,
                      label: 'Storage',
                      trailing: Text(
                        'In memory only',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
