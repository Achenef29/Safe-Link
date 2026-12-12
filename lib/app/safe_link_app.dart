import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../features/authentication/auth_screen.dart';

class SafeLinkApp extends StatelessWidget {
  const SafeLinkApp({super.key});

  static const teal = AppColors.teal;
  static const canvas = AppColors.canvas;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SAFE-LINK',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Keep light until every feature screen is restyled to use theme colours
      // instead of hard-coded ones. Then switch to ThemeMode.system.
      themeMode: ThemeMode.light,
      home: const AuthScreen(),
    );
  }
}
