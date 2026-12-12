import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Always-visible exit control for people who need to leave the app quickly.
///
/// [onExit] should reset navigation to a neutral screen. On Android the app is
/// then also sent away via [SystemNavigator.pop]. A production panic-exit must
/// be threat-modelled and tested with survivors before release.
class QuickExitButton extends StatelessWidget {
  const QuickExitButton({super.key, required this.onExit});

  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Tooltip(
        message: 'Quick exit',
        child: FilledButton.icon(
          onPressed: () {
            onExit();
            SystemNavigator.pop();
          },
          icon: const Icon(Icons.close_rounded, size: 18),
          label: const Text('Exit'),
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            backgroundColor: scheme.errorContainer,
            foregroundColor: scheme.onErrorContainer,
            textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
