import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show NumberFormat;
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
import '../../research_search/data/external_link_launcher.dart';
import '../data/tanzil_quran.dart';
import '../domain/quran_models.dart';
import 'quran_providers.dart';

/// أقسام فهرس المصحف.
enum QuranIndexSection { surahs, juz, hizb, bookmarks }

/// شاشة القرآن: فهرس السور من بيانات Tanzil الموثقة. لا تُعرض الآيات حتى
/// يُعتمد خط عثماني متخصص (docs/FONTS-POLICY.md).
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
        return const _SurahIndex();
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

/// فهرس السور من `quran-data.xml` المحقق. غير تفاعلي حتى يُعتمد خط المصحف.
class _SurahIndex extends ConsumerWidget {
  const _SurahIndex();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final fmt = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    );
    return ref
        .watch(quranTextProvider)
        .when(
          loading: () => const AtharCard(
            key: Key('quran-index-loading'),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => AtharCard(
            key: const Key('quran-index-error'),
            child: AtharEmptyState(
              compact: true,
              icon: Icons.error_outline_rounded,
              title: l10n.quranLoadFailedTitle,
              message: l10n.quranLoadFailedBody,
            ),
          ),
          data: (quran) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ContinueReading(quran: quran, isAr: isAr, fmt: fmt),
              Text(
                l10n.quranTextAwaitsFont,
                key: const Key('quran-awaits-font'),
                style: muted,
              ),
              const SizedBox(height: AtharSpacing.md),
              AtharCard(
                key: const Key('quran-surah-index'),
                padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
                child: Column(
                  children: [
                    for (final s in quran.surahs)
                      _SurahTile(surah: s, isAr: isAr, fmt: fmt),
                  ],
                ),
              ),
              const SizedBox(height: AtharSpacing.md),
              Text(
                l10n.quranSourceAttribution,
                key: const Key('quran-attribution'),
                style: muted,
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('quran-open-tanzil'),
                  onPressed: () => ref
                      .read(externalLinkLauncherProvider)
                      .open(TanzilAssets.sourceUri),
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: Text(l10n.quranOpenTanzil),
                ),
              ),
            ],
          ),
        );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({
    required this.surah,
    required this.isAr,
    required this.fmt,
  });

  final SurahInfo surah;
  final bool isAr;
  final NumberFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final place = surah.place == RevelationPlace.meccan
        ? l10n.quranMeccan
        : l10n.quranMedinan;
    final name = isAr ? surah.nameAr : surah.nameTranslit;
    final count = fmt.format(surah.ayahCount);
    return Semantics(
      key: Key('surah-${surah.number}'),
      // عقدة مستقلة لكل سورة، فلا يدمجها قارئ الشاشة مع ما حولها.
      container: true,
      label: l10n.quranSurahSemantics(
        fmt.format(surah.number),
        name,
        place,
        count,
      ),
      excludeSemantics: true,
      child: ListTile(
        onTap: () => context.go(AppRoutes.quranSurah(surah.number)),
        leading: Container(
          width: 44,
          height: 44,
          padding: const EdgeInsets.all(AtharSpacing.xs),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outlineVariant),
          ),
          // يصغر الرقم داخل الدائرة عند تكبير الخط بدل أن يتجاوزها.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              fmt.format(surah.number),
              style: theme.textTheme.labelLarge,
            ),
          ),
        ),
        title: Text(name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // بالإنجليزية يُضاف الاسم العربي من البيانات نفسها، تحت الاسم
            // اللاتيني لا بجانبه، فلا يضيّق العنوان.
            if (!isAr)
              Text(
                surah.nameAr,
                textDirection: TextDirection.rtl,
                style: theme.textTheme.titleSmall,
              ),
            Text(l10n.quranSurahMeta(place, count)),
          ],
        ),
      ),
    );
  }
}

/// متابعة القراءة من آخر آية فُتحت في هذه الجلسة.
class _ContinueReading extends ConsumerWidget {
  const _ContinueReading({
    required this.quran,
    required this.isAr,
    required this.fmt,
  });

  final QuranText quran;
  final bool isAr;
  final NumberFormat fmt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(quranSessionPositionProvider);
    if (position == null || !quran.contains(position)) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final surah = quran.surah(position.surah);
    return Padding(
      padding: const EdgeInsets.only(bottom: AtharSpacing.md),
      child: AtharCard(
        key: const Key('quran-continue'),
        padding: EdgeInsets.zero,
        child: ListTile(
          leading: const Icon(Icons.bookmark_outline_rounded),
          title: Text(l10n.quranContinueTitle),
          subtitle: Text(
            l10n.quranContinueBody(
              isAr ? surah.nameAr : surah.nameTranslit,
              fmt.format(position.ayah),
            ),
          ),
          onTap: () => context.go(
            AppRoutes.quranSurah(position.surah, ayah: position.ayah),
          ),
        ),
      ),
    );
  }
}
