import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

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

/// أقسام فهرس المصحف.
enum QuranIndexSection { surahs, juz, hizb, bookmarks }

/// شاشة القرآن: تصميم الواجهة فقط. لا نص قرآني قبل تضمين مصدر Tanzil الموثق.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  /// عدد الأجزاء والأحزاب في المصحف (تقسيم ثابت).
  static const juzCount = 30;
  static const hizbCount = 60;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  QuranIndexSection _section = QuranIndexSection.surahs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    var i = 0;
    return AtharPage(
      body: AtharListView(
        children: [
          const SizedBox(height: AtharSpacing.sm),
          AtharFadeIn(
            index: i++,
            child: AtharPageHeader(
              icon: Icons.menu_book_rounded,
              title: l10n.navQuran,
              subtitle: l10n.quranSubtitle,
              bottom: TextField(
                key: const Key('quran-search'),
                enabled: false,
                decoration: InputDecoration(
                  hintText: l10n.quranSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          AtharFadeIn(
            index: i++,
            child: AtharStatusBanner(phase: '4', message: l10n.quranStatusMessage),
          ),
          AtharSectionHeader(title: l10n.lastReadTitle),
          AtharFadeIn(
            index: i++,
            child: AtharCard(
              key: const Key('last-read'),
              child: AtharEmptyState(
                compact: true,
                icon: Icons.bookmark_border_rounded,
                title: l10n.lastReadTitle,
                message: l10n.lastReadEmpty,
              ),
            ),
          ),
          const SizedBox(height: AtharSpacing.md),
          AtharFadeIn(
            index: i++,
            child: AtharFeatureCard(
              icon: Icons.chrome_reader_mode_outlined,
              title: l10n.mushafSpaceTitle,
              description: l10n.mushafSpaceBody,
              badge: l10n.comingSoon,
            ),
          ),
          const SizedBox(height: AtharSpacing.md),
          AtharFadeIn(
            index: i++,
            child: AtharFeatureCard(
              icon: Icons.lightbulb_outline_rounded,
              title: l10n.tafsirSpaceTitle,
              description: l10n.tafsirSpaceBody,
              badge: l10n.comingSoon,
            ),
          ),
          AtharSectionHeader(title: l10n.quranIndexTitle),
          Wrap(
            spacing: AtharSpacing.sm,
            runSpacing: AtharSpacing.sm,
            children: [
              for (final s in QuranIndexSection.values)
                ChoiceChip(
                  key: Key('quran-section-${s.name}'),
                  label: Text(_label(l10n, s)),
                  selected: _section == s,
                  onSelected: (_) => setState(() => _section = s),
                ),
            ],
          ),
          const SizedBox(height: AtharSpacing.md),
          AnimatedSwitcher(
            duration: reduceMotion(context) ? Duration.zero : AtharDurations.medium,
            child: KeyedSubtree(
              key: ValueKey(_section),
              child: _sectionBody(context, l10n, theme),
            ),
          ),
        ],
      ),
    );
  }

  String _label(AppLocalizations l10n, QuranIndexSection s) => switch (s) {
        QuranIndexSection.surahs => l10n.quranTabSurahs,
        QuranIndexSection.juz => l10n.quranTabJuz,
        QuranIndexSection.hizb => l10n.quranTabHizb,
        QuranIndexSection.bookmarks => l10n.quranTabBookmarks,
      };

  Widget _sectionBody(BuildContext context, AppLocalizations l10n, ThemeData theme) {
    switch (_section) {
      case QuranIndexSection.surahs:
        return AtharCard(
          child: AtharEmptyState(
            compact: true,
            icon: Icons.format_list_numbered_rtl_rounded,
            title: l10n.surahsEmptyTitle,
            message: l10n.surahsEmptyBody,
          ),
        );
      case QuranIndexSection.juz:
        return _NumberGrid(
          count: QuranScreen.juzCount,
          semantic: l10n.juzLabel,
          note: l10n.indexPreviewNote,
        );
      case QuranIndexSection.hizb:
        return _NumberGrid(
          count: QuranScreen.hizbCount,
          semantic: l10n.hizbLabel,
          note: l10n.indexPreviewNote,
        );
      case QuranIndexSection.bookmarks:
        return AtharCard(
          child: AtharEmptyState(
            compact: true,
            icon: Icons.bookmarks_outlined,
            title: l10n.bookmarksEmptyTitle,
            message: l10n.bookmarksEmptyBody,
          ),
        );
    }
  }
}

/// شبكة أرقام الأجزاء أو الأحزاب — معاينة غير تفاعلية حتى تضمين النص.
class _NumberGrid extends StatelessWidget {
  const _NumberGrid({required this.count, required this.semantic, required this.note});

  final int count;
  final String Function(int) semantic;
  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final fmt = NumberFormat.decimalPattern(Localizations.localeOf(context).toLanguageTag());
    return AtharCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AtharSpacing.sm,
            runSpacing: AtharSpacing.sm,
            alignment: WrapAlignment.center,
            children: [
              for (var n = 1; n <= count; n++)
                Semantics(
                  label: semantic(n),
                  excludeSemantics: true,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AtharRadius.sm),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Text(fmt.format(n), style: theme.textTheme.titleSmall),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AtharSpacing.md),
          Text(
            note,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
