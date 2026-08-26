import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class UtilityCard extends StatelessWidget {
  const UtilityCard({
    required this.index,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.emphasized = false,
    this.onTap,
    super.key,
  });

  final String index;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool emphasized;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final cardColor = emphasized
        ? (isDark ? AppColors.darkElevatedSurface : AppColors.lightInk)
        : colors.surface;
    final foreground = emphasized ? AppColors.darkInk : colors.onSurface;
    final borderColor = emphasized ? AppColors.signal : theme.dividerColor;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Ink(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: emphasized ? 1.5 : 1),
            boxShadow: emphasized && !isDark
                ? const [
                    BoxShadow(
                      offset: Offset(3, 3),
                      blurRadius: 0,
                      color: Color(0xFF171717),
                    ),
                  ]
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    index,
                    style: AppTextStyles.eyebrow(
                      emphasized ? AppColors.signal : foreground,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    icon,
                    size: 22,
                    color: emphasized ? AppColors.signal : foreground,
                  ),
                ],
              ),
              const Spacer(),
              Text(title, style: AppTextStyles.cardTitle(foreground)),
              const SizedBox(height: 6),
              Text(
                subtitle.toUpperCase(),
                style: AppTextStyles.eyebrow(
                  foreground.withValues(alpha: 0.64),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
