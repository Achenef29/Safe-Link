import 'package:flutter/material.dart';

import '../../../core/settings/app_settings.dart';
import '../../../shared/widgets/info_banner.dart';
import '../../../shared/widgets/page_hero.dart';
import '../../../shared/widgets/section_header.dart';

class AccessibilityScreen extends StatelessWidget {
  const AccessibilityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Accessibility')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: settings,
          builder: (context, _) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            final percent = (settings.textScale * 100).round();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                const PageHero(
                  title: 'Make it comfortable',
                  subtitle:
                      'Adjust appearance and text size. Changes apply right away.',
                  icon: Icons.accessibility_new_rounded,
                ),
                const SizedBox(height: 24),
                const SectionHeader('Appearance'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SegmentedButton<ThemeMode>(
                      expandedInsets: EdgeInsets.zero,
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_outlined),
                          label: Text('Auto'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (selection) {
                        settings.themeMode = selection.first;
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader('Text size'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('A', style: TextStyle(fontSize: 14)),
                            Expanded(
                              child: Slider(
                                value: settings.textScale,
                                min: AppSettings.minTextScale,
                                max: AppSettings.maxTextScale,
                                divisions: 13,
                                label: '$percent%',
                                onChanged: (value) =>
                                    settings.textScale = value,
                              ),
                            ),
                            const Text('A', style: TextStyle(fontSize: 24)),
                          ],
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'This is how text will look across SAFE-LINK.',
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'Current size: $percent%',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: settings.textScale == 1.0
                                  ? null
                                  : () => settings.textScale = 1.0,
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const InfoBanner(
                  icon: Icons.info_outline_rounded,
                  message: 'Preferences are kept in memory for this '
                      'demonstration and reset when the app restarts. Text '
                      'size is applied on top of your phone\'s own setting.',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
