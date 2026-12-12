import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum BannerTone { calm, warning, urgent }

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.icon,
    required this.message,
    this.title,
    this.tone = BannerTone.calm,
    this.onTap,
  });

  final IconData icon;
  final String? title;
  final String message;
  final BannerTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final Color background;
    final Color foreground;
    switch (tone) {
      case BannerTone.calm:
        background = scheme.primaryContainer;
        foreground = scheme.onPrimaryContainer;
      case BannerTone.warning:
        background = AppColors.amberSoft;
        foreground = AppColors.amber;
      case BannerTone.urgent:
        background = scheme.errorContainer;
        foreground = scheme.onErrorContainer;
    }

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: foreground, size: 26),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(
                        title!,
                        style: TextStyle(
                          color: foreground,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    if (title != null) const SizedBox(height: 2),
                    Text(
                      message,
                      style: TextStyle(
                        color: foreground,
                        height: 1.4,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2),
                  child: Icon(Icons.chevron_right_rounded, color: foreground),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
