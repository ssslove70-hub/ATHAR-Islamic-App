import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_feature_card.dart';
import '../../../core/widgets/athar_motion.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_page_header.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../core/widgets/athar_status.dart';
import '../../../core/widgets/under_development_view.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/memorization_tool.dart';

/// العرض المرئي لكل أداة.
(IconData, String, String) memorizationToolView(AppLocalizations l10n, MemorizationTool t) =>
    switch (t) {
      MemorizationTool.newMemorization => (Icons.add_circle_outline_rounded, l10n.toolNew, l10n.toolNewDesc),
      MemorizationTool.review => (Icons.replay_rounded, l10n.toolReview, l10n.toolReviewDesc),
      MemorizationTool.test => (Icons.quiz_outlined, l10n.toolTest, l10n.toolTestDesc),
      MemorizationTool.log => (Icons.history_rounded, l10n.toolLog, l10n.toolLogDesc),
      MemorizationTool.plan => (Icons.calendar_month_outlined, l10n.toolPlan, l10n.toolPlanDesc),
      MemorizationTool.reviewPlan => (Icons.event_repeat_rounded, l10n.toolReviewPlan, l10n.toolReviewPlanDesc),
      MemorizationTool.mutashabihat => (Icons.compare_arrows_rounded, l10n.toolMutashabihat, l10n.toolMutashabihatDesc),
      MemorizationTool.recitation => (Icons.mic_none_rounded, l10n.toolRecitation, l10n.toolRecitationDesc),
      MemorizationTool.circles => (Icons.groups_outlined, l10n.toolCircles, l10n.toolCirclesDesc),
    };

class MemorizationScreen extends StatelessWidget {
  const MemorizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var i = 0;
    return AtharPage(
      body: AtharListView(
        children: [
          const SizedBox(height: AtharSpacing.sm),
          AtharFadeIn(
            index: i++,
            child: AtharPageHeader(
              icon: Icons.auto_stories_rounded,
              title: l10n.navMemorization,
              subtitle: l10n.hifzSubtitle,
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          AtharFadeIn(
            index: i++,
            child: AtharStatusBanner(phase: '5', message: l10n.hifzStatusMessage),
          ),
          AtharSectionHeader(title: l10n.hifzProgressTitle),
          AtharFadeIn(index: i++, child: const _ProgressCard()),
          AtharSectionHeader(title: l10n.hifzToolsTitle),
          for (final t in MemorizationTool.values) ...[
            AtharFadeIn(
              index: i++,
              child: Builder(
                builder: (context) {
                  final (icon, title, desc) = memorizationToolView(l10n, t);
                  return AtharFeatureCard(
                    key: Key('hifz-tool-${t.id}'),
                    icon: icon,
                    title: title,
                    description: desc,
                    onTap: () => context.go(AppRoutes.memorizationTool(t.id)),
                  );
                },
              ),
            ),
            const SizedBox(height: AtharSpacing.sm),
          ],
          const SizedBox(height: AtharSpacing.sm),
          Text(
            l10n.hifzTeacherNote,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

/// بطاقة التقدم: مؤشرات فارغة صريحة — لا نسب أو نتائج وهمية.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final metrics = [l10n.hifzMemorized, l10n.hifzReviewed, l10n.hifzWeak];
    return AtharCard(
      key: const Key('hifz-progress'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final m in metrics)
                Expanded(
                  child: Column(
                    children: [
                      SizedBox.square(
                        dimension: 56,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: scheme.outlineVariant, width: 5),
                          ),
                          child: Center(
                            child: Text('—', style: theme.textTheme.titleMedium),
                          ),
                        ),
                      ),
                      const SizedBox(height: AtharSpacing.xs),
                      Text(m, textAlign: TextAlign.center, style: theme.textTheme.labelMedium),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: AtharSpacing.md),
          Text(
            l10n.hifzProgressEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// الصفحة الداخلية لأداة: «قيد التطوير» مع وصف ما ستقدمه.
class MemorizationToolScreen extends StatelessWidget {
  const MemorizationToolScreen({super.key, required this.toolId});

  final String toolId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tool = MemorizationTool.byId(toolId);
    if (tool == null) {
      return UnderDevelopmentView(
        title: l10n.navMemorization,
        phase: '5',
        icon: Icons.auto_stories_outlined,
      );
    }
    final (icon, title, desc) = memorizationToolView(l10n, tool);
    return UnderDevelopmentView(title: title, phase: tool.phase, icon: icon, description: desc);
  }
}
