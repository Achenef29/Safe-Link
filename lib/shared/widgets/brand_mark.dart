import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Rounded logo tile used on the sign-in screen and in app bars.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.teal, AppColors.tealDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(Icons.link_rounded, color: Colors.white, size: size * 0.58),
    );
  }
}
