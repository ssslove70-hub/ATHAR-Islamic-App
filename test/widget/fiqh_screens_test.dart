import 'package:athar/core/data/data_providers.dart';
import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/isnad/domain/isnad_chain.dart';
import 'package:athar/features/isnad/presentation/isnad_providers.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

// بيانات اختبار محايدة؛ لا محتوى فقهي حقيقي.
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

typedef Seeded = ({
  String issue,
  String hanafi,
  String maliki,
  String hadith,
  String quranEv,
  String hadithEv,
});

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  Future<(ProviderContainer, AtharDatabase)> setup(
    WidgetTester tester, {
    String lang = 'ar',
    ThemeMode theme = ThemeMode.light,
  }) async {
    usePhoneSize(tester);
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final c = makeContainer(
      overrides: [atharDatabaseProvider.overrideWithValue(db)],
    );
    c.read(settingsProvider.notifier)
      ..setLanguage(lang)
      ..setThemeMode(theme);
    await tester.pumpWidget(appFor(c));
    await settle(tester);
    return (c, db);
  }

  Future<Seeded> seed(WidgetTester tester, ProviderContainer c) async =>
      (await tester.runAsync(() async {
        final r = await c.read(fiqhRepositoryProvider.future);
        final src = await r.addSource(title: 'مصدر اختبار', edition: 'ط3');
        final n = await r.addNarrator(name: 'راو اختبار');
        final h = await r.addHadith(title: 'حديث اختبار', matn: 'متن اختبار');
        await r.addIsnad(
          hadithId: h.id,
          rawText: 'إسناد اختبار',
          chain: [ChainLink(name: n.name, narratorId: n.id)],
          citation: Citation(src.id),
        );
        final i = await r.addIssue(title: 'مسألة اختبار', chapter: 'taharah');
        final a = await r.addPosition(
          issueId: i.id,
          school: FiqhSchool.hanafi,
          position: 'قول اختبار أ',
          quotedText: 'نص منقول أ',
          citation: Citation(src.id, volume: '2', page: '14'),
        );
        final b = await r.addPosition(
          issueId: i.id,
          school: FiqhSchool.maliki,
          position: 'قول اختبار ب',
          quotedText: 'نص منقول ب',
          citation: Citation(src.id, page: '9'),
        );
        final q = await r.addEvidence(
          issueId: i.id,
          positionId: a.id,
          kind: EvidenceKind.quran,
          ayahKey: '2:255',
          text: 'دليل اختبار قرآني',
          istidlal: 'وجه اختبار',
          citation: Citation(src.id),
        );
        final he = await r.addEvidence(
          issueId: i.id,
          positionId: b.id,
          kind: EvidenceKind.hadith,
          hadithId: h.id,
          text: 'دليل اختبار حديثي',
          citation: Citation(src.id),
        );
        return (
          issue: i.id,
          hanafi: a.id,
          maliki: b.id,
          hadith: h.id,
          quranEv: q.id,
          hadithEv: he.id,
        );
      }))!;

  // الموضع الظاهر، ومنه ما فُتح بـ push فوق المسار.
  String location(ProviderContainer c) =>
      c.read(appRouterProvider).state.uri.toString();

  Future<void> scrollTo(
    WidgetTester tester,
    Finder f,
    String list, {
    bool up = false,
  }) async {
    await tester.scrollUntilVisible(
      f,
      up ? -300 : 300,
      maxScrolls: 200,
      scrollable: find
          .descendant(
            of: find.byKey(Key(list)),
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
    testWidgets('path from the fiqh section to an empty encyclopedia ($lang)', (
      tester,
    ) async {
      final (c, db) = await setup(tester, lang: lang, theme: theme);
      c.read(appRouterProvider).go(AppRoutes.scienceSection('fiqh'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('science-fiqh-encyclopedia')));
      await settle(tester);
      expect(location(c), AppRoutes.fiqh);
      expect(find.byKey(const Key('fiqh-notice')), findsOneWidget);
      expect(
        find.text(
          lang == 'ar'
              ? 'لا مسائل بعد. أضف مسألة بمصدرها أو استورد ملفًا موثقًا.'
              : 'No issues yet. Add an issue with its source, or import a documented file.',
        ),
        findsOneWidget,
      );
      expect(
        await tester.runAsync(() => db.select(db.fiqhIssues).get()),
        isEmpty,
      );
    });

    testWidgets(
      'issue: positions kept apart, with evidence and citations ($lang)',
      (tester) async {
        final (c, _) = await setup(tester, lang: lang, theme: theme);
        final s = await seed(tester, c);
        c.read(appRouterProvider).go(AppRoutes.fiqh);
        await settle(tester);
        expect(find.byKey(const Key('fiqh-chapter-taharah')), findsOneWidget);
        await tester.tap(find.byKey(Key('fiqh-issue-${s.issue}')));
        await settle(tester);

        expect(find.byKey(Key('fiqh-position-${s.hanafi}')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(Key('fiqh-position-${s.hanafi}')),
            matching: find.text(lang == 'ar' ? 'الحنفية' : 'Hanafi'),
          ),
          findsOneWidget,
        );
        final citation = tester.widget<Text>(
          find.byKey(Key('fiqh-citation-${s.hanafi}')),
        );
        expect(citation.data, contains('مصدر اختبار'));
        expect(citation.data, contains('ط3'));
        expect(citation.data, contains('2'));
        expect(citation.data, contains('14'));
        // Each position carries its own quoted-text layer.
        for (final id in [s.hanafi, s.maliki]) {
          await scrollTo(
            tester,
            find.byKey(Key('fiqh-position-$id')),
            'fiqh-issue-list',
          );
          expect(
            find.descendant(
              of: find.byKey(Key('fiqh-position-$id')),
              matching: find.text(
                lang == 'ar' ? 'النص المنقول' : 'Quoted text',
              ),
            ),
            findsOneWidget,
          );
        }
        await scrollTo(
          tester,
          find.byKey(Key('fiqh-evidence-${s.quranEv}')),
          'fiqh-issue-list',
          up: true,
        );
        expect(
          find.descendant(
            of: find.byKey(Key('fiqh-evidence-${s.quranEv}')),
            matching: find.text(
              lang == 'ar' ? 'وجه الاستدلال المنقول' : 'Transmitted reasoning',
            ),
          ),
          findsOneWidget,
        );
        await scrollTo(
          tester,
          find.byKey(Key('fiqh-position-${s.maliki}')),
          'fiqh-issue-list',
        );
        // The evidence sits under its own position, not the other one.
        expect(
          find.descendant(
            of: find.byKey(Key('fiqh-position-${s.maliki}')),
            matching: find.byKey(Key('fiqh-evidence-${s.hadithEv}')),
          ),
          findsOneWidget,
        );

        // Favorite.
        await tester.tap(find.byKey(const Key('fiqh-favorite')));
        await settle(tester);
        expect(find.byIcon(Icons.star_rounded), findsOneWidget);
        final favs = await tester.runAsync(() async {
          final f = await c.read(favoritesRepositoryProvider.future);
          return f.contains(ContentRef(RefType.fiqhIssue, s.issue));
        });
        expect(favs, isTrue);

        // Evidence -> hadith and its isnads.
        await scrollTo(
          tester,
          find.byKey(Key('fiqh-open-hadith-${s.hadithEv}')),
          'fiqh-issue-list',
        );
        await tester.tap(find.byKey(Key('fiqh-open-hadith-${s.hadithEv}')));
        await settle(tester);
        expect(location(c), AppRoutes.isnadHadith(s.hadith));
        c.read(appRouterProvider).pop();
        await settle(tester);

        // Evidence -> ayah in the reader.
        await scrollTo(
          tester,
          find.byKey(Key('fiqh-open-ayah-${s.quranEv}')),
          'fiqh-issue-list',
          up: true,
        );
        await tester.tap(find.byKey(Key('fiqh-open-ayah-${s.quranEv}')));
        await settle(tester);
        expect(location(c), AppRoutes.quranSurah(2, ayah: 255));
      },
    );
  }

  testWidgets('comparison keeps one column per position, not merged', (
    tester,
  ) async {
    final (c, _) = await setup(tester);
    final s = await seed(tester, c);
    c.read(appRouterProvider).go(AppRoutes.fiqhIssue(s.issue));
    await settle(tester);
    await tester.tap(find.byKey(const Key('fiqh-compare')));
    await settle(tester);
    expect(location(c), AppRoutes.fiqhCompare(s.issue));
    final columns = find.byKey(const Key('fiqh-compare-columns'));
    expect(
      find.descendant(
        of: columns,
        matching: find.byKey(Key('fiqh-position-${s.hanafi}')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: columns, matching: find.text('نص منقول أ')),
      findsOneWidget,
    );
    await tester.drag(columns, const Offset(400, 0));
    await settle(tester);
    expect(
      find.descendant(
        of: columns,
        matching: find.byKey(Key('fiqh-position-${s.maliki}')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('search inside positions opens the issue', (tester) async {
    final (c, _) = await setup(tester);
    final s = await seed(tester, c);
    c.read(appRouterProvider).go(AppRoutes.fiqh);
    await settle(tester);
    await tester.tap(find.byKey(const Key('fiqh-mode-positions')));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('fiqh-search')), 'منقول ب');
    await settle(tester);
    await tester.tap(find.byKey(Key('fiqh-position-hit-${s.maliki}')));
    await settle(tester);
    expect(location(c), AppRoutes.fiqhIssue(s.issue));
  });

  testWidgets(
    'an unapproved tarjih stays hidden; an approved one is labelled',
    (tester) async {
      final (c, db) = await setup(tester);
      final s = await seed(tester, c);
      final t = (await tester.runAsync(() async {
        final r = await c.read(fiqhRepositoryProvider.future);
        return r.addEditorialNote(
          issueId: s.issue,
          kind: EditorialKind.tarjih,
          body: 'ترجيح اختبار',
        );
      }))!;
      c.read(appRouterProvider).go(AppRoutes.fiqhIssue(s.issue));
      await settle(tester);
      expect(find.text('ترجيح اختبار'), findsNothing);
      await scrollTo(
        tester,
        find.byKey(const Key('fiqh-pending-tarjih')),
        'fiqh-issue-list',
      );
      expect(find.byKey(const Key('fiqh-pending-tarjih')), findsOneWidget);

      await tester.runAsync(
        () => db.customStatement(
          "UPDATE fiqh_editorial_notes SET status = 'approved' WHERE id = ?",
          [t.id],
        ),
      );
      c.read(isnadRefreshProvider.notifier).bump();
      await settle(tester);
      await scrollTo(
        tester,
        find.byKey(Key('fiqh-note-${t.id}')),
        'fiqh-issue-list',
      );
      expect(
        find.descendant(
          of: find.byKey(Key('fiqh-note-${t.id}')),
          matching: find.text('ترجيح محرر'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(Key('fiqh-note-${t.id}')),
          matching: find.text('تحرير علمي'),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'editors: a new issue is saved; a position without a source is refused',
    (tester) async {
      final (c, db) = await setup(tester);
      c.read(appRouterProvider).go(AppRoutes.fiqhNewIssue);
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('fiqh-issue-title')),
        'مسألة اختبار',
      );
      await tester.tap(find.byKey(const Key('isnad-save')));
      await settle(tester);
      final issues = (await tester.runAsync(
        () => db.select(db.fiqhIssues).get(),
      ))!;
      expect(issues.single.title, 'مسألة اختبار');
      expect(issues.single.status, ScholarlyStatus.draft);

      c.read(appRouterProvider).go(AppRoutes.fiqhAddPosition(issues.single.id));
      await settle(tester);
      await tester.enterText(
        find.byKey(const Key('fiqh-position-text')),
        'قول',
      );
      await tester.enterText(
        find.byKey(const Key('fiqh-position-quoted')),
        'نص',
      );
      await tester.ensureVisible(find.byKey(const Key('isnad-save')));
      // فوق شريط التنقل السفلي.
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -300));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('isnad-save')));
      await settle(tester);
      expect(find.text('مطلوب'), findsWidgets);
      expect(
        await tester.runAsync(() => db.select(db.fiqhPositions).get()),
        isEmpty,
      );
    },
  );

  testWidgets('submitting an issue also submits the draft source it cites', (
    tester,
  ) async {
    final (c, db) = await setup(tester);
    final s = await seed(tester, c);
    c.read(appRouterProvider).go(AppRoutes.fiqhIssue(s.issue));
    await settle(tester);
    await tester.tap(find.byKey(const Key('fiqh-submit')));
    await settle(tester);
    final st = (await tester.runAsync(() async {
      final issue = await (db.select(
        db.fiqhIssues,
      )..where((t) => t.id.equals(s.issue))).getSingle();
      final src = await db.select(db.scholarlySources).getSingle();
      final pos = await db.select(db.fiqhPositions).get();
      return (issue.status, src.status, pos.map((p) => p.status).toSet());
    }))!;
    expect(st.$1, 'in_review');
    expect(st.$2, 'in_review');
    expect(st.$3, {'in_review'});
    expect(tester.takeException(), isNull);
  });
}
