import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_empty_state.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../research_search/data/external_link_launcher.dart';
import '../domain/quran_models.dart';
import '../domain/tafsir_source.dart';
import 'quran_providers.dart';

/// شاشة السورة: اختيار الآية والتنقل بينها، ثم تفسيرها والاستماع إليها.
///
/// كل ما فيها مربوط بهوية الآية [AyahRef]. نص الآية يمر عبر
/// [QuranAyahText] وحده، فيُعرض تلقائيًا حين يُعتمد خط المصحف.
class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({super.key, required this.surah, this.initialAyah});

  final int surah;
  final int? initialAyah;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  AyahRef? _current;

  void _select(AyahRef ref) {
    setState(() => _current = ref);
    this.ref.read(quranSessionPositionProvider.notifier).set(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    return ref
        .watch(quranTextProvider)
        .when(
          loading: () => const AtharPage(
            body: Center(
              child: CircularProgressIndicator(key: Key('reader-loading')),
            ),
          ),
          error: (_, _) => AtharPage(
            title: l10n.navQuran,
            body: AtharEmptyState(
              key: const Key('reader-error'),
              icon: Icons.error_outline_rounded,
              title: l10n.quranLoadFailedTitle,
              message: l10n.quranLoadFailedBody,
            ),
          ),
          data: (quran) {
            final start = AyahRef(widget.surah, widget.initialAyah ?? 1);
            if (_current == null) {
              final first = AyahRef(widget.surah, 1);
              if (!quran.contains(first)) {
                return AtharPage(
                  title: l10n.navQuran,
                  body: AtharEmptyState(
                    key: const Key('reader-not-found'),
                    icon: Icons.search_off_rounded,
                    title: l10n.quranSurahNotFound,
                    message: l10n.quranSurahNotFoundBody,
                  ),
                );
              }
              // آية غير موجودة في الرابط: تبدأ السورة من أولها.
              _current = quran.contains(start) ? start : first;
              final opened = _current!;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  ref.read(quranSessionPositionProvider.notifier).set(opened);
                }
              });
            }
            final current = _current!;
            final surah = quran.surah(current.surah);
            return AtharPage(
              title: isAr ? surah.nameAr : surah.nameTranslit,
              body: AtharListView(
                children: [
                  _AyahNavigator(
                    quran: quran,
                    current: current,
                    onSelect: _select,
                  ),
                  const SizedBox(height: AtharSpacing.md),
                  QuranAyahText(ayah: quran.ayah(current)),
                  const SizedBox(height: AtharSpacing.md),
                  _TafsirCard(ref: current),
                  const SizedBox(height: AtharSpacing.md),
                  const _RecitationCard(),
                ],
              ),
            );
          },
        );
  }
}

NumberFormat _fmt(BuildContext context) => NumberFormat.decimalPattern(
  Localizations.localeOf(context).toLanguageTag(),
);

/// هوية الآية المختارة، والسابقة والتالية، واختيار رقم الآية.
class _AyahNavigator extends StatelessWidget {
  const _AyahNavigator({
    required this.quran,
    required this.current,
    required this.onSelect,
  });

  final QuranText quran;
  final AyahRef current;
  final ValueChanged<AyahRef> onSelect;

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final fmt = _fmt(context);
    final count = quran.surah(current.surah).ayahCount;
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.quranChooseAyah),
        children: [
          SizedBox(
            width: 320,
            height: 360,
            child: GridView.builder(
              key: const Key('ayah-picker'),
              padding: const EdgeInsets.all(AtharSpacing.sm),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 64,
                mainAxisSpacing: AtharSpacing.xs,
                crossAxisSpacing: AtharSpacing.xs,
              ),
              itemCount: count,
              itemBuilder: (context, i) => TextButton(
                key: Key('pick-ayah-${i + 1}'),
                onPressed: () => Navigator.pop(context, i + 1),
                child: FittedBox(child: Text(fmt.format(i + 1))),
              ),
            ),
          ),
        ],
      ),
    );
    if (picked != null) onSelect(AyahRef(current.surah, picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fmt = _fmt(context);
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final surah = quran.surah(current.surah);
    final place = surah.place == RevelationPlace.meccan
        ? l10n.quranMeccan
        : l10n.quranMedinan;
    final prev = quran.previous(current);
    final next = quran.next(current);
    return AtharCard(
      key: const Key('ayah-navigator'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.quranSurahMeta(place, fmt.format(surah.ayahCount)),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AtharSpacing.sm),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.quranAyahIdentity(
                isAr ? surah.nameAr : surah.nameTranslit,
                fmt.format(current.ayah),
              ),
              key: const Key('ayah-identity'),
              style: theme.textTheme.titleMedium,
            ),
          ),
          Text(
            current.key,
            key: const Key('ayah-key'),
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.start,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AtharSpacing.sm),
          Wrap(
            spacing: AtharSpacing.sm,
            runSpacing: AtharSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton(
                key: const Key('ayah-prev'),
                onPressed: prev == null ? null : () => onSelect(prev),
                child: Text(l10n.quranPrevAyah),
              ),
              FilledButton.tonal(
                key: const Key('ayah-choose'),
                onPressed: () => _pick(context),
                child: Text(
                  l10n.quranAyahOf(
                    fmt.format(current.ayah),
                    fmt.format(surah.ayahCount),
                  ),
                ),
              ),
              OutlinedButton(
                key: const Key('ayah-next'),
                onPressed: next == null ? null : () => onSelect(next),
                child: Text(l10n.quranNextAyah),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// نقطة عرض نص الآية الوحيدة.
///
/// تعرض النص حرفيًا بخط المصحف المعتمد في [AtharFonts.familyFor]. ما دام
/// الخط غير معتمد ترمي السياسة [UnsupportedError]، فتظهر ملاحظة ولا يظهر
/// النص بأي خط بديل. اعتماد الخط لاحقًا يكفي لظهور النص هنا دون تعديل.
class QuranAyahText extends StatelessWidget {
  const QuranAyahText({super.key, required this.ayah});

  final Ayah ayah;

  static String? _approvedFamily() {
    try {
      return AtharFonts.familyFor(ContentKind.quran);
    } on UnsupportedError {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final family = _approvedFamily();
    if (family == null) {
      return AtharCard(
        key: const Key('ayah-text-awaits-font'),
        child: Row(
          children: [
            Icon(
              Icons.font_download_off_outlined,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AtharSpacing.sm),
            Expanded(
              child: Text(
                AppLocalizations.of(context).quranAyahTextAwaitsFont,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      );
    }
    return AtharCard(
      key: const Key('ayah-text'),
      child: Text(
        ayah.text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.justify,
        style: TextStyle(fontFamily: family, fontSize: 26, height: 2),
      ),
    );
  }
}

/// بطاقة التفسير المختصر للآية المختارة، منفصلة عن نص القرآن.
class _TafsirCard extends ConsumerWidget {
  const _TafsirCard({required this.ref});

  final AyahRef ref;

  @override
  Widget build(BuildContext context, WidgetRef widgetRef) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AtharCard(
      key: const Key('tafsir-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.menu_book_outlined),
              const SizedBox(width: AtharSpacing.sm),
              Expanded(
                child: Text(
                  l10n.tafsirTitle(ref.key),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AtharSpacing.sm),
          Text(l10n.tafsirSourceName, style: theme.textTheme.titleSmall),
          Text(l10n.tafsirPublisher, style: theme.textTheme.bodySmall),
          const SizedBox(height: AtharSpacing.sm),
          if (!MukhtasarTafsir.textLicensed)
            Text(
              l10n.tafsirNotBundled,
              key: const Key('tafsir-not-bundled'),
              style: theme.textTheme.bodyMedium,
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('tafsir-open-official'),
              onPressed: () => widgetRef
                  .read(externalLinkLauncherProvider)
                  .open(MukhtasarTafsir.officialSite),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l10n.tafsirOpenOfficial),
            ),
          ),
        ],
      ),
    );
  }
}

/// حالة الاستماع بصدق: لا أزرار تشغيل ما دام لا مصدر مرخص ولا مشغل.
class _RecitationCard extends StatelessWidget {
  const _RecitationCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AtharCard(
      key: const Key('recitation-unavailable'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.headphones_outlined),
          const SizedBox(width: AtharSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.recitationTitle, style: theme.textTheme.titleMedium),
                const SizedBox(height: AtharSpacing.xs),
                Text(
                  l10n.recitationUnavailable,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
