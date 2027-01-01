import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/core/widgets/athar_page.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/isnad/domain/isnad_chain.dart';
import 'package:athar/features/isnad/presentation/isnad_providers.dart';
import 'package:athar/features/research_search/data/external_link_launcher.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

class _FakeLauncher implements ExternalLinkLauncher {
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 60; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 50));
    if (find.byType(CircularProgressIndicator).evaluate().isEmpty && i > 2) {
      break;
    }
  }
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  Future<(ProviderContainer, _FakeLauncher, IsnadRepository)> setup(
    WidgetTester tester, {
    String lang = 'ar',
    ThemeMode theme = ThemeMode.light,
  }) async {
    usePhoneSize(tester);
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final launcher = _FakeLauncher();
    final c = makeContainer(
      overrides: [
        atharDatabaseProvider.overrideWithValue(db),
        externalLinkLauncherProvider.overrideWithValue(launcher),
      ],
    );
    c.read(settingsProvider.notifier)
      ..setLanguage(lang)
      ..setThemeMode(theme);
    final repo = (await tester.runAsync(
      () => c.read(isnadRepositoryProvider.future),
    ))!;
    await tester.pumpWidget(appFor(c));
    await settle(tester);
    return (c, launcher, repo);
  }

  /// يمرر القائمة التي تحمل [list] حتى يظهر [f]، ثم ينتظر استعلامات Drift.
  Future<void> scrollTo(
    WidgetTester tester,
    Finder f, {
    Finder? list,
    bool up = false,
  }) async {
    await tester.scrollUntilVisible(
      f,
      up ? -600 : 600,
      maxScrolls: 300,
      scrollable: find
          .descendant(
            of: list ?? find.byKey(const Key('library-list')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await settle(tester);
  }

  for (final (lang, theme) in [
    ('ar', ThemeMode.light),
    ('en', ThemeMode.dark),
  ]) {
    testWidgets(
      'unified search: each source separate, with its state ($lang, ${theme.name})',
      (tester) async {
        final (c, launcher, _) = await setup(tester, lang: lang, theme: theme);
        c.read(appRouterProvider).go(AppRoutes.librarySearch('الرحمن الرحيم'));
        await settle(tester);

        // Tanzil: the bundled text, verbatim, with its position.
        expect(find.byKey(const Key('library-source-tanzil')), findsOneWidget);
        expect(find.textContaining('1:3'), findsWidgets);
        // Shamela: a verified search template carries the phrase.
        await scrollTo(tester, find.byKey(const Key('library-source-shamela')));
        await tester.tap(
          find.descendant(
            of: find.byKey(const Key('library-source-shamela')),
            matching: find.byIcon(Icons.open_in_new),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          launcher.opened.single.toString(),
          'https://shamela.ws/search?q=${Uri.encodeQueryComponent('الرحمن الرحيم')}',
        );
        // The keyed API stays unconnected: no server key here.
        await scrollTo(
          tester,
          find.byKey(const Key('library-source-quran-foundation')),
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('library-source-quran-foundation')),
            matching: find.text(
              lang == 'ar'
                  ? 'ينتظر المفتاح على الخادم'
                  : 'Awaiting the server key',
            ),
          ),
          findsOneWidget,
        );
        // The unverified site has no link at all.
        await scrollTo(
          tester,
          find.byKey(const Key('library-source-hadith-independent')),
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('library-source-hadith-independent')),
            matching: find.byIcon(Icons.open_in_new),
          ),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('comparison shows book, author, edition, volume, page and link', (
    tester,
  ) async {
    final (c, _, repo) = await setup(tester);
    await tester.runAsync(() async {
      final src = await repo.addSource(
        title: 'مصدر اختبار',
        author: 'مؤلف اختبار',
        edition: 'طبعة اختبار',
      );
      final n = await repo.addNarrator(
        name: 'الرحمن اختبار',
        bio: 'ترجمة',
        bioSource: Citation(src.id, volume: '3', page: '12'),
      );
      await repo.addCriticStatement(
        narratorId: n.id,
        critic: 'ناقد',
        statement: 'قول',
        citation: Citation(src.id, page: '4'),
      );
    });
    c.read(appRouterProvider).go(AppRoutes.librarySearch('الرحمن'));
    await settle(tester);

    final pick = find.byTooltip('اختر للمقارنة');
    await tester.ensureVisible(pick.first);
    await tester.pumpAndSettle();
    await tester.tap(pick.first);
    await tester.pump();
    await scrollTo(tester, find.byKey(const Key('library-source-local-isnad')));
    final mine = find
        .descendant(
          of: find.byKey(const Key('library-source-local-isnad')),
          matching: find.byTooltip('اختر للمقارنة'),
        )
        .first;
    await tester.ensureVisible(mine);
    await tester.pumpAndSettle();
    await tester.tap(mine);
    await tester.pump();
    await scrollTo(tester, find.byKey(const Key('library-compare')), up: true);
    await tester.tap(find.byKey(const Key('library-compare')));
    await settle(tester);

    expect(find.text('المقارنة'), findsOneWidget);
    expect(find.text('المؤلف: مؤلف اختبار'), findsOneWidget);
    expect(find.text('الطبعة: طبعة اختبار'), findsOneWidget);
    expect(find.text('الجزء: 3'), findsOneWidget);
    expect(find.text('الصفحة: 12'), findsOneWidget);
    expect(find.textContaining('tanzil.net'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registry: nine sciences, each entry with its documented state', (
    tester,
  ) async {
    final (c, launcher, _) = await setup(tester);
    c.read(appRouterProvider).go(AppRoutes.libraryRegistry);
    await settle(tester);
    for (final t in [
      'الحديث والسنة',
      'التاريخ والسيرة',
      'المخطوطات',
      'المكتبات العامة',
    ]) {
      await scrollTo(tester, find.text(t));
      expect(find.text(t), findsOneWidget);
    }
    await scrollTo(tester, find.text('الحديث والسنة'));
    await tester.tap(find.text('الحديث والسنة'));
    await tester.pumpAndSettle();
    await scrollTo(
      tester,
      find.byKey(const Key('library-entry-alifta-sunnah')),
    );
    expect(
      find.byKey(const Key('library-entry-alifta-sunnah')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('library-entry-alifta-sunnah')),
        matching: find.text('يحتاج موافقة حقوقية'),
      ),
      findsOneWidget,
    );
    expect(launcher.opened, isEmpty);
  });

  testWidgets(
    'hadith page links to routes, narrators, critics and takhrij libraries',
    (tester) async {
      final (c, _, repo) = await setup(tester);
      final id = await tester.runAsync(() async {
        final src = await repo.addSource(title: 'مصدر اختبار');
        final n = await repo.addNarrator(name: 'راوي اختبار');
        await repo.addCriticStatement(
          narratorId: n.id,
          critic: 'ناقد اختبار',
          statement: 'قول اختبار',
          citation: Citation(src.id, page: '2'),
        );
        final h = await repo.addHadith(title: 'حديث اختبار', matn: 'نص اختبار');
        await repo.addIsnad(
          hadithId: h.id,
          citation: Citation(src.id, page: '9'),
          rawText: 'حدثنا راوي اختبار',
          chain: [
            ChainLink(name: 'راوي اختبار', form: 'حدثنا', narratorId: n.id),
          ],
        );
        return h.id;
      });
      c.read(appRouterProvider).go(AppRoutes.isnadHadith(id!));
      await settle(tester);
      await tester.tap(find.byKey(const Key('hadith-library')));
      await settle(tester);

      expect(find.text('حدثنا راوي اختبار'), findsOneWidget);
      expect(find.text('مصدر اختبار · 9'), findsOneWidget);
      expect(find.text('ناقد اختبار: قول اختبار'), findsOneWidget);
      await scrollTo(
        tester,
        find.byKey(const Key('library-entry-hadith-takhrij')),
      );
      expect(
        find.byKey(const Key('library-entry-hadith-takhrij')),
        findsOneWidget,
      );
      await scrollTo(
        tester,
        find.byKey(const Key('library-entry-hadith-mustalah')),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ayah card: a source-linked hadith and tafsir libraries, no tafsir text',
    (tester) async {
      final (c, launcher, repo) = await setup(tester);
      await tester.runAsync(() async {
        final src = await repo.addSource(title: 'تفسير اختبار');
        final h = await repo.addHadith(title: 'حديث مربوط', matn: 'نص اختبار');
        await repo.addAyahHadithLink(
          ayahKey: '2:255',
          hadithId: h.id,
          citation: Citation(src.id, page: '5'),
        );
      });
      c.read(appRouterProvider).go(AppRoutes.quranSurah(2, ayah: 255));
      await settle(tester);
      await scrollTo(
        tester,
        find.byKey(const Key('ayah-library-card')),
        list: find.byType(AtharListView),
      );
      expect(find.text('حديث مربوط'), findsOneWidget);
      await tester.ensureVisible(find.text('Quran.com'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quran.com'));
      await tester.pumpAndSettle();
      expect(launcher.opened.single.toString(), 'https://quran.com/2/255');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('the research screen opens the library with its phrase', (
    tester,
  ) async {
    final (c, _, _) = await setup(tester);
    c.read(appRouterProvider).go(AppRoutes.researchSearch);
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'الرحمن');
    await tester.pump();
    await scrollTo(
      tester,
      find.byKey(const Key('research-open-library')),
      list: find.byType(AtharListView),
    );
    await tester.tap(find.byKey(const Key('research-open-library')));
    await settle(tester);
    expect(c.read(appRouterProvider).state.uri.queryParameters['q'], 'الرحمن');
    expect(find.byKey(const Key('library-source-tanzil')), findsOneWidget);
  });
}
