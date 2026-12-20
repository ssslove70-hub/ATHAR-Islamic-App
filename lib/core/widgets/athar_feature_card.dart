import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'athar_card.dart';
import 'athar_status.dart';

/// بطاقة ميزة: أيقونة موحدة + عنوان + وصف + شارة حالة اختيارية.
class AtharFeatureCard extends StatelessWidget {
  const AtharFeatureCard({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.badge,
    this.onTap,
    this.layout = AtharFeatureLayout.horizontal,
  });

  final IconData icon;
  final String title;
  final String? description;
  final String? badge;
  final VoidCallback? onTap;
  final AtharFeatureLayout layout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iconBox = Container(
      width: AtharSizes.featureIconBox,
      height: AtharSizes.featureIconBox,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(AtharRadius.sm),
      ),
      child: Icon(icon, color: scheme.onPrimaryContainer),
    );
    final titleText = Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
    );
    final desc = description == null
        ? null
        : Text(
            description!,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          );

    final Widget content = switch (layout) {
      AtharFeatureLayout.horizontal => Row(
          children: [
            iconBox,
            const SizedBox(width: AtharSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  titleText,
                  if (desc != null) ...[const SizedBox(height: AtharSpacing.xxs), desc],
                  if (badge != null) ...[
                    const SizedBox(height: AtharSpacing.xs),
                    AtharStatusChip(label: badge!),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                color: scheme.onSurfaceVariant,
              ),
          ],
        ),
      AtharFeatureLayout.tile => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            iconBox,
            const SizedBox(height: AtharSpacing.md),
            titleText,
            if (desc != null) ...[const SizedBox(height: AtharSpacing.xxs), desc],
            if (badge != null) ...[
              const SizedBox(height: AtharSpacing.sm),
              AtharStatusChip(label: badge!),
            ],
          ],
        ),
    };

    return AtharCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AtharSpacing.md + 2),
      child: content,
    );
  }
}

enum AtharFeatureLayout { horizontal, tile }
