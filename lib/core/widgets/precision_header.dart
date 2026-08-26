import 'package:flutter/material.dart';

import '../theme/app_text_styles.dart';

class PrecisionHeader extends StatelessWidget {
  const PrecisionHeader({
    required this.index,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String index;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(index, style: AppTextStyles.eyebrow(colors.onSurface)),
            const SizedBox(width: 10),
            Expanded(child: Divider(color: Theme.of(context).dividerColor)),
          ],
        ),
        const SizedBox(height: 18),
        Text(title, style: AppTextStyles.pageTitle(colors.onSurface)),
        const SizedBox(height: 8),
        Text(
          subtitle.toUpperCase(),
          style: AppTextStyles.eyebrow(
            colors.onSurface.withValues(alpha: 0.58),
          ),
        ),
      ],
    );
  }
}
