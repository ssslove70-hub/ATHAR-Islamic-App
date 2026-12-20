import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';
import 'athar_card.dart';

/// رأس صفحة بارز بتدرج الهوية: أيقونة + عنوان + وصف + محتوى إضافي اختياري.
class AtharPageHeader extends StatelessWidget {
  const AtharPageHeader({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.bottom,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AtharCard(
      gradient: AtharGradients.hero(theme.brightness),
      borderRadius: AtharRadius.hero,
      padding: const EdgeInsets.all(AtharSpacing.xl - 4),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -24,
            top: -24,
            child: Icon(icon, size: 120, color: Colors.white.withValues(alpha: 0.06)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: AtharSizes.featureIconBox,
                    height: AtharSizes.featureIconBox,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AtharRadius.sm),
                      border: Border.all(
                        color: theme.colorScheme.tertiary.withValues(alpha: 0.7),
                      ),
                    ),
                    child: Icon(icon, color: Colors.white),
                  ),
                  const Spacer(),
                  ?trailing,
                ],
              ),
              const SizedBox(height: AtharSpacing.lg),
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(height: AtharSpacing.xs),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
              ),
              if (bottom != null) ...[
                const SizedBox(height: AtharSpacing.lg),
                bottom!,
              ],
            ],
          ),
        ],
      ),
    );
  }
}
