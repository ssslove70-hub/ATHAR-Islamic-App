import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../../../../core/widgets/athar_card.dart';
import '../../../../core/widgets/athar_status.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/research_source.dart';
import '../research_source_view.dart';

/// بطاقة مصدر: الاسم والوصف والنطاق وحالة التكامل وزر فتح الموقع الرسمي.
class ResearchSourceCard extends StatelessWidget {
  const ResearchSourceCard({
    super.key,
    required this.source,
    required this.onOpen,
  });

  final ResearchSource source;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (icon, name, desc) = researchSourceView(l10n, source);
    return AtharCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: AtharSizes.featureIconBox,
                height: AtharSizes.featureIconBox,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AtharRadius.sm),
                ),
                child: Icon(icon, color: scheme.onPrimaryContainer),
              ),
              const SizedBox(width: AtharSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: AtharSpacing.xxs),
                    Text(desc, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: AtharSpacing.xs),
                    // النطاق يُعرض باتجاه LTR دائمًا ليُقرأ كما هو.
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        source.host,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AtharSpacing.md),
          Wrap(
            spacing: AtharSpacing.sm,
            runSpacing: AtharSpacing.xs,
            children: [
              AtharStatusChip(label: l10n.researchModeExternal, icon: Icons.open_in_new_rounded),
              AtharStatusChip(label: researchStatusLabel(l10n, source.status), icon: Icons.info_outline_rounded),
            ],
          ),
          const SizedBox(height: AtharSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: OutlinedButton.icon(
              key: Key('research-open-${source.id}'),
              onPressed: onOpen,
              icon: const Icon(Icons.open_in_new_rounded, size: AtharSizes.iconSm + 2),
              // قارئ الشاشة يسمع اسم المصدر مع الفعل، والزر يحتفظ بإجراء اللمس.
              label: Semantics(
                label: l10n.researchOpenSemantics(name),
                excludeSemantics: true,
                child: Text(l10n.researchOpen),
              ),
              style: OutlinedButton.styleFrom(minimumSize: const Size(AtharSizes.minTouch, AtharSizes.minTouch)),
            ),
          ),
        ],
      ),
    );
  }
}
