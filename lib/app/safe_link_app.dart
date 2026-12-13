import 'package:flutter/material.dart';

import '../core/settings/app_settings.dart';
import '../core/theme/app_theme.dart';
import '../features/authentication/auth_screen.dart';

class SafeLinkApp extends StatelessWidget {
  const SafeLinkApp({super.key});

  static const teal = AppColors.teal;
  static const canvas = AppColors.canvas;

  @override
  Widget build(BuildContext context) {
    final settings = AppSettings.instance;

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'SAFE-LINK',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          builder: (context, child) {
            final media = MediaQuery.of(context);
            final system = media.textScaler.scale(1.0);
            final scale = (system * settings.textScale).clamp(0.8, 2.0);

            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(scale.toDouble()),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: const AuthScreen(),
        );
      },
    );
  }
}
