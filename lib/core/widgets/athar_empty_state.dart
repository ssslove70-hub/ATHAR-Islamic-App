import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// حالة فارغة صادقة: لا بيانات بعد، مع سبب واضح وإجراء اختياري.
class AtharEmptyState extends StatelessWidget {
  const AtharEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  /// نسخة مضغوطة داخل البطاقات.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final circle = compact ? 48.0 : 88.0;
    return Padding(
      padding: EdgeInsets.all(compact ? AtharSpacing.sm : AtharSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: circle,
            height: circle,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  scheme.primaryContainer,
                  scheme.primaryContainer.withValues(alpha: 0.35),
                ],
              ),
              border: Border.all(color: scheme.tertiary.withValues(alpha: 0.5)),
            ),
            child: Icon(
              icon,
              size: compact ? AtharSizes.icon : AtharSizes.iconXl * 0.75,
              color: scheme.onPrimaryContainer,
            ),
          ),
          SizedBox(height: compact ? AtharSpacing.sm : AtharSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: (compact ? theme.textTheme.titleSmall : theme.textTheme.titleLarge)
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AtharSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (action != null) ...[
            const SizedBox(height: AtharSpacing.lg),
            action!,
          ],
        ],
      ),
    );
  }
}
