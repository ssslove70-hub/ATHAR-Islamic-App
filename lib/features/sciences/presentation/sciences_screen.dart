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
import '../domain/science_section.dart';

/// (أيقونة، عنوان، وصف، موضوعات) لكل قسم.
(IconData, String, String, String) scienceSectionView(
  AppLocalizations l10n,
  ScienceSection s,
) =>
    switch (s) {
      ScienceSection.quranSciences => (Icons.menu_book_rounded, l10n.sciQuran, l10n.sciQuranDesc, l10n.sciQuranTopics),
      ScienceSection.hadith => (Icons.format_quote_rounded, l10n.sciHadith, l10n.sciHadithDesc, l10n.sciHadithTopics),
      ScienceSection.fiqh => (Icons.balance_rounded, l10n.sciFiqh, l10n.sciFiqhDesc, l10n.sciFiqhTopics),
      ScienceSection.aqeedah => (Icons.brightness_7_outlined, l10n.sciAqeedah, l10n.sciAqeedahDesc, l10n.sciAqeedahTopics),
      ScienceSection.usul => (Icons.account_tree_outlined, l10n.sciUsul, l10n.sciUsulDesc, l10n.sciUsulTopics),
      ScienceSection.seerah => (Icons.route_outlined, l10n.sciSeerah, l10n.sciSeerahDesc, l10n.sciSeerahTopics),
      ScienceSection.tajweed => (Icons.graphic_eq_rounded, l10n.sciTajweed, l10n.sciTajweedDesc, l10n.sciTajweedTopics),
      ScienceSection.arabic => (Icons.translate_rounded, l10n.sciArabic, l10n.sciArabicDesc, l10n.sciArabicTopics),
      ScienceSection.library => (Icons.local_library_outlined, l10n.sciLibrary, l10n.sciLibraryDesc, l10n.sciLibraryTopics),
    };

class SciencesScreen extends StatelessWidget {
  const SciencesScreen({super.key});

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
              icon: Icons.school_rounded,
              title: l10n.navSciences,
              subtitle: l10n.sciencesSubtitle,
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          AtharFadeIn(
            index: i++,
            child: AtharStatusBanner(phase: '4–7', title: l10n.comingSoon, message: l10n.sciencesNote),
          ),
          const SizedBox(height: AtharSpacing.lg),
          AtharFadeIn(
            index: i++,
            child: AtharFeatureCard(
              key: const Key('science-research-search'),
              icon: Icons.travel_explore_rounded,
              title: l10n.researchTitle,
              description: l10n.researchCardDesc,
              onTap: () => context.go(AppRoutes.researchSearch),
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          LayoutBuilder(
            builder: (context, c) {
              final columns = c.maxWidth >= 560 ? 2 : 1;
              final width = (c.maxWidth - AtharSpacing.md * (columns - 1)) / columns;
              return Wrap(
                spacing: AtharSpacing.md,
                runSpacing: AtharSpacing.md,
                children: [
                  for (final s in ScienceSection.values)
                    SizedBox(
                      width: width,
                      child: AtharFadeIn(
                        index: i++,
                        child: Builder(
                          builder: (context) {
                            final (icon, title, desc, _) = scienceSectionView(l10n, s);
                            return AtharFeatureCard(
                              key: Key('science-${s.id}'),
                              icon: icon,
                              title: title,
                              description: desc,
                              onTap: () => context.go(AppRoutes.scienceSection(s.id)),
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

/// الشاشة الداخلية لقسم علمي: التعريف + ما سيحتويه + حالة التطوير.
class ScienceSectionScreen extends StatelessWidget {
  const ScienceSectionScreen({super.key, required this.sectionId});

  final String sectionId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final section = ScienceSection.byId(sectionId);
    if (section == null) {
      return UnderDevelopmentView(title: l10n.navSciences, phase: '7', icon: Icons.school_outlined);
    }
    final (icon, title, desc, topics) = scienceSectionView(l10n, section);
    final theme = Theme.of(context);
    return AtharPage(
      title: title,
      body: AtharListView(
        children: [
          AtharPageHeader(icon: icon, title: title, subtitle: desc),
          const SizedBox(height: AtharSpacing.lg),
          AtharStatusBanner(phase: section.phase),
          if (section == ScienceSection.hadith) ...[
            AtharFeatureCard(
              key: const Key('science-isnad-tree'),
              icon: Icons.account_tree_outlined,
              title: l10n.isnadTitle,
              description: l10n.isnadCardDesc,
              onTap: () => context.go(AppRoutes.isnad),
            ),
            const SizedBox(height: AtharSpacing.lg),
          ],
          if (section == ScienceSection.fiqh) ...[
            AtharFeatureCard(
              key: const Key('science-fiqh-encyclopedia'),
              icon: Icons.balance_rounded,
              title: l10n.fiqhTitle,
              description: l10n.fiqhCardDesc,
              onTap: () => context.go(AppRoutes.fiqh),
            ),
            const SizedBox(height: AtharSpacing.lg),
          ],
          AtharSectionHeader(title: l10n.sciTopicsTitle),
          AtharCard(
            child: Wrap(
              spacing: AtharSpacing.sm,
              runSpacing: AtharSpacing.sm,
              children: [
                for (final t in topics.split(' · '))
                  Chip(
                    avatar: Icon(Icons.circle, size: 8, color: theme.colorScheme.tertiary),
                    label: Text(t),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          Text(
            l10n.sciContentNote,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
