import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/athar_database.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_scholarly_text.dart';
import '../../../core/theme/app_typography.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../fiqh/presentation/fiqh_providers.dart';
import '../../isnad/presentation/isnad_providers.dart';
import '../domain/library_registry.dart';
import 'library_registry_screen.dart';
import 'library_search_screen.dart' show openLibraryLink;

/// أقوال النقاد في راوٍ، بمصادرها (منقولة كما هي، لا حكم آلي).
final narratorCriticsProvider =
    FutureProvider.family<List<CriticStatement>, String>((ref, id) async {
      ref.watch(isnadRefreshProvider);
      final r = await ref.watch(isnadRepositoryProvider.future);
      return r.criticStatementsOf(id);
    }, retry: (_, _) => null);

/// الأحاديث المربوطة بآية بربط موثق بمصدر (تفسير أو تخريج).
final ayahHadithsProvider =
    FutureProvider.family<List<({AyahHadithLink link, Hadith hadith})>, String>(
      (ref, key) async {
        ref.watch(isnadRefreshProvider);
        final r = await ref.watch(isnadRepositoryProvider.future);
        return r.hadithsOfAyah(key);
      },
      retry: (_, _) => null,
    );

/// أول كلمات النص للبحث في المكتبات (لا يُعدَّل النص نفسه).
String searchPhrase(String text, {int words = 6}) =>
    text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).take(words).join(' ');

/// صلات الحديث بالعلوم: طرقه بمصادرها، ورواته وأقوال النقاد فيهم، ثم كتب
/// التخريج والعلل والشروح والمصطلح في المكتبات التي تحفظها.
class HadithLibraryScreen extends ConsumerWidget {
  const HadithLibraryScreen({super.key, required this.hadithId});

  final String hadithId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final v = ref.watch(hadithViewProvider(hadithId)).value;
    return AtharPage(
      title: l10n.libHadithLinks,
      body: v == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              key: const Key('library-list'),
              padding: const EdgeInsets.all(AtharSpacing.lg),
              children: [
                AtharScholarlyText(v.hadith.matn, kind: ContentKind.hadith),
                const SizedBox(height: AtharSpacing.sm),
                FilledButton.icon(
                  key: const Key('hadith-library-search'),
                  icon: const Icon(Icons.travel_explore),
                  label: Text(l10n.libSearchLibraries),
                  onPressed: () => context.push(
                    AppRoutes.librarySearch(searchPhrase(v.hadith.matn)),
                  ),
                ),
                _Heading(l10n.libRoutes),
                for (final i in v.isnads)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: AtharScholarlyText(i.rawText),
                    subtitle: Text(
                      [
                        v.sources[i.sourceId]?.title ?? '',
                        ?i.volume,
                        ?i.page,
                      ].where((x) => x.isNotEmpty).join(' · '),
                    ),
                  ),
                if (v.isnads.isEmpty)
                  Text(
                    l10n.libNoneDocumented,
                    style: theme.textTheme.bodySmall,
                  ),
                _Heading(l10n.libNarratorsAndCritics),
                for (final n in v.narrators.values)
                  _NarratorCritics(narrator: n),
                if (v.narrators.isEmpty)
                  Text(
                    l10n.libNoneDocumented,
                    style: theme.textTheme.bodySmall,
                  ),
                FiqhCitingList(hadithId: hadithId),
                _Heading(l10n.libHadithWorks),
                for (final id in const [
                  'hadith-takhrij',
                  'hadith-atraf',
                  'hadith-ilal',
                  'hadith-shuruh',
                  'hadith-mustalah',
                ])
                  if (librarySource(id) case final s?)
                    LibraryEntryCard(source: s),
              ],
            ),
    );
  }
}

class _NarratorCritics extends ConsumerWidget {
  const _NarratorCritics({required this.narrator});

  final Narrator narrator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final critics =
        ref.watch(narratorCriticsProvider(narrator.id)).value ?? const [];
    return AtharCard(
      onTap: () => context.push(AppRoutes.isnadNarrator(narrator.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(narrator.name, style: theme.textTheme.titleSmall),
          for (final c in critics)
            AtharScholarlyText('${c.critic}: ${c.statement}'),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: AtharSpacing.lg,
      bottom: AtharSpacing.sm,
    ),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// صلات الآية بالعلوم في قارئ المصحف: أحاديث مربوطة بمصدر، ومكتبات
/// التفسير وأسباب النزول والقراءات. لا نص تفسير: لا نص مرخص بعد.
class AyahLibraryCard extends ConsumerWidget {
  const AyahLibraryCard({super.key, required this.surah, required this.ayah});

  final int surah;
  final int ayah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final key = '$surah:$ayah';
    final linked = ref.watch(ayahHadithsProvider(key)).value ?? const [];
    // الصيغة quran.com/{سورة}/{آية} تحولت عند التحقق إلى صفحة الآية نفسها.
    final quranCom = Uri.parse('https://quran.com/$surah/$ayah');
    return AtharCard(
      child: Column(
        key: const Key('ayah-library-card'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.libAyahLinks, style: theme.textTheme.titleMedium),
          Text(l10n.libAyahLinksNote, style: theme.textTheme.bodySmall),
          for (final (:link, :hadith) in linked)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(hadith.title),
              subtitle: Text(
                [?link.note, ?link.volume, ?link.page].join(' · '),
              ),
              onTap: () => context.push(AppRoutes.isnadHadith(hadith.id)),
            ),
          FiqhCitingList(ayahKey: key),
          Wrap(
            spacing: AtharSpacing.xs,
            children: [
              for (final id in const [
                'quran-tafsir',
                'quran-asbab',
                'quran-qiraat',
              ])
                if (librarySource(id) case final s?)
                  ActionChip(
                    label: Text(
                      s.name(Localizations.localeOf(context).languageCode),
                    ),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AtharPage(
                          title: s.name(
                            Localizations.localeOf(context).languageCode,
                          ),
                          body: ListView(
                            padding: const EdgeInsets.all(AtharSpacing.lg),
                            children: [LibraryEntryCard(source: s)],
                          ),
                        ),
                      ),
                    ),
                  ),
              ActionChip(
                avatar: const Icon(Icons.open_in_new, size: 16),
                label: const Text('Quran.com'),
                onPressed: () => openLibraryLink(context, ref, quranCom),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// المسائل الفقهية التي يُستدل فيها بالآية أو بالحديث. لا يظهر شيء إن لم
/// توجد مسألة موثقة.
class FiqhCitingList extends ConsumerWidget {
  const FiqhCitingList({super.key, this.ayahKey, this.hadithId});

  final String? ayahKey;
  final String? hadithId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final issues =
        ref
            .watch(
              fiqhIssuesCitingProvider((ayahKey: ayahKey, hadithId: hadithId)),
            )
            .value ??
        const [];
    if (issues.isEmpty) return const SizedBox.shrink();
    return Column(
      key: const Key('fiqh-citing'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Heading(l10n.fiqhCitingIssues),
        for (final i in issues)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.balance_rounded),
            title: Text(i.title),
            onTap: () => context.push(AppRoutes.fiqhIssue(i.id)),
          ),
      ],
    );
  }
}
