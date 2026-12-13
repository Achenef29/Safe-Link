import 'package:flutter/material.dart';

import '../../../core/settings/app_settings.dart';
import '../../../shared/widgets/feature_card.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';
import '../../safety_resources/presentation/safety_resources_screen.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                const PageHero(
                  title: 'Your privacy',
                  subtitle: 'Control what appears on your device and see what '
                      'this demonstration stores.',
                  icon: Icons.privacy_tip_outlined,
                ),
                const SizedBox(height: 24),
                const SectionHeader('Notifications'),
                Card(
                  child: SwitchListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    title: const Text(
                      'Discreet previews',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Show general wording instead of message details.',
                    ),
                    value: settings.discreetNotifications,
                    onChanged: (value) =>
                        settings.discreetNotifications = value,
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader('Leaving quickly'),
                const InfoBanner(
                  icon: Icons.logout_rounded,
                  message: 'The red Exit button at the top of the survivor '
                      'home screen signs you out and closes the app on '
                      'Android. On iPhone it returns to the sign-in screen, '
                      'but the app may stay open in the background.',
                ),
                const SizedBox(height: 24),
                const SectionHeader('Data in this demo'),
                const InfoBanner(
                  icon: Icons.warning_amber_rounded,
                  tone: BannerTone.warning,
                  message: 'Nothing is sent or saved. Records live in '
                      'temporary memory and disappear when the app '
                      'restarts. Do not enter real personal or sensitive '
                      'information.',
                ),
                const SizedBox(height: 24),
                FeatureCard(
                  icon: Icons.devices_outlined,
                  title: 'Digital privacy tips',
                  subtitle: 'Read guidance on device and account privacy',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SafetyResourcesScreen(),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
