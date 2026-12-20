import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_tokens.dart';

/// شارة صغيرة (مثل «المرحلة 4» أو «قريبًا»).
class AtharStatusChip extends StatelessWidget {
  const AtharStatusChip({super.key, required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AtharSpacing.sm + 2,
        vertical: AtharSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(AtharRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: scheme.onTertiaryContainer),
            const SizedBox(width: AtharSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// شريط حالة يوضح أن القسم قيد التطوير، والمرحلة المخطط لها.
class AtharStatusBanner extends StatelessWidget {
  const AtharStatusBanner({
    super.key,
    required this.phase,
    this.title,
    this.message,
  });

  /// رقم المرحلة في docs/ROADMAP.md.
  final String phase;

  /// العنوان؛ الافتراضي «قيد التطوير».
  final String? title;

  /// الرسالة؛ الافتراضية تذكر المرحلة.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      container: true,
      liveRegion: false,
      child: Container(
        padding: const EdgeInsets.all(AtharSpacing.md + 2),
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(AtharRadius.md),
          border: Border.all(color: scheme.tertiary.withValues(alpha: 0.45)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.construction_rounded, color: scheme.onTertiaryContainer),
            const SizedBox(width: AtharSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title ?? l10n.underDevelopmentTitle,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: scheme.onTertiaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AtharSpacing.xxs),
                  Text(
                    message ?? l10n.underDevelopmentBody(phase),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onTertiaryContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
