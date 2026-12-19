import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_empty_state.dart';
import '../../../core/widgets/athar_feature_card.dart';
import '../../../core/widgets/athar_motion.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_page_header.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../core/widgets/athar_status.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/adhkar_category.dart';

(IconData, String) adhkarCategoryView(AppLocalizations l10n, AdhkarCategory c) =>
    switch (c) {
      AdhkarCategory.morning => (Icons.wb_sunny_outlined, l10n.adhkarMorning),
      AdhkarCategory.evening => (Icons.wb_twilight_rounded, l10n.adhkarEvening),
      AdhkarCategory.sleep => (Icons.bedtime_outlined, l10n.adhkarSleep),
      AdhkarCategory.waking => (Icons.alarm_on_outlined, l10n.adhkarWaking),
      AdhkarCategory.prayer => (Icons.mosque_outlined, l10n.adhkarPrayer),
      AdhkarCategory.ruqyah => (Icons.healing_outlined, l10n.adhkarRuqyah),
      AdhkarCategory.quranicDuas => (Icons.menu_book_outlined, l10n.adhkarQuranicDuas),
      AdhkarCategory.propheticDuas =>
        (Icons.volunteer_activism_outlined, l10n.adhkarPropheticDuas),
    };

class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var i = 0;
    return AtharPage(
      title: l10n.adhkarTitle,
      body: AtharListView(
        children: [
          AtharFadeIn(
            index: i++,
            child: AtharPageHeader(
              icon: Icons.wb_twilight_rounded,
              title: l10n.adhkarTitle,
              subtitle: l10n.adhkarSubtitle,
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          AtharStatusBanner(phase: '6', message: l10n.adhkarNote),
          const SizedBox(height: AtharSpacing.lg),
          LayoutBuilder(
            builder: (context, c) {
              final columns = c.maxWidth >= 520 ? 3 : 2;
              final width = (c.maxWidth - AtharSpacing.md * (columns - 1)) / columns;
              return Wrap(
                spacing: AtharSpacing.md,
                runSpacing: AtharSpacing.md,
                children: [
                  for (final cat in AdhkarCategory.values)
                    SizedBox(
                      width: width,
                      child: AtharFadeIn(
                        index: i++,
                        child: Builder(
                          builder: (context) {
                            final (icon, title) = adhkarCategoryView(l10n, cat);
                            return AtharFeatureCard(
                              key: Key('adhkar-${cat.id}'),
                              layout: AtharFeatureLayout.tile,
                              icon: icon,
                              title: title,
                              onTap: () => context.push(AppRoutes.adhkarCategory(cat.id)),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// صفحة تصنيف: حالة فارغة صادقة حتى إضافة المتون الموثقة.
class AdhkarCategoryScreen extends StatelessWidget {
  const AdhkarCategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final cat = AdhkarCategory.byId(categoryId) ?? AdhkarCategory.morning;
    final (icon, title) = adhkarCategoryView(l10n, cat);
    return AtharPage(
      title: title,
      body: AtharListView(
        children: [
          AtharCard(
            child: AtharEmptyState(
              icon: icon,
              title: l10n.adhkarCategoryEmptyTitle,
              message: l10n.adhkarCategoryEmptyBody,
            ),
          ),
          AtharSectionHeader(title: l10n.adhkarAnatomyTitle),
          AtharCard(
            child: Wrap(
              spacing: AtharSpacing.sm,
              runSpacing: AtharSpacing.sm,
              children: [
                for (final f in l10n.adhkarFields.split(' · '))
                  Chip(
                    avatar: Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: theme.colorScheme.primary,
                    ),
                    label: Text(f),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          Center(child: AtharStatusChip(label: l10n.plannedPhase('6'))),
        ],
      ),
    );
  }
}
