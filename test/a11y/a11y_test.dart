import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/isnad/domain/isnad_chain.dart';
import 'package:athar/features/isnad/presentation/isnad_providers.dart';
import 'package:athar/features/library/presentation/library_links.dart';
import 'package:athar/features/review/data/review_gateway.dart';
import 'package:athar/features/review/presentation/review_providers.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/review/review_fake.dart';
import '../helpers/test_app.dart';
import '../widget/fiqh_screens_test.dart' show settle;

/// إتاحة الوصول في الشاشات الأساسية: أحجام عناصر اللمس وأسماؤها وتباين النص
/// (إرشادات Flutter)، وتكبير الخط إلى 200% دون قص أو Overflow، بالعربية
/// والوضع الفاتح وبالإنجليزية والوضع الداكن. بيانات اختبار محايدة.
typedef Seed = ({String issue, String hadith});

final _screens = <String, String Function(Seed)>{
  'account': (_) => AppRoutes.account,
  'library': (_) => AppRoutes.library,
  'library search': (_) => AppRoutes.librarySearch('اختبار'),
  'hadith': (s) => AppRoutes.isnadHadith(s.hadith),
  'hadith library': (_) => '',
  'fiqh home': (_) => AppRoutes.fiqh,
  'fiqh issue': (s) => AppRoutes.fiqhIssue(s.issue),
  'fiqh compare': (s) => AppRoutes.fiqhCompare(s.issue),
  'review queue': (_) => AppRoutes.review,
  'review log': (_) => AppRoutes.review,
};

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  Future<void> open(
    WidgetTester tester,
    String screen, {
    required String lang,
    required ThemeMode theme,
    double textScale = 1.0,
  }) async {
    usePhoneSize(tester);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(() => tester.runAsync(db.close));
    final gateway =
        FakeReviewGateway(
            roles: {ReviewRole.approver},
            items: [
              testItem('1'),
              testItem('2', entity: 'hadiths'),
            ],
          )
          ..revisionRows.addAll([
            testRevision(0),
            testRevision(1, action: 'reject'),
          ]);
    final c = makeContainer(
      overrides: [
        atharDatabaseProvider.overrideWithValue(db),
        reviewGatewayProvider.overrideWith((ref) async => gateway),
        reviewActionsProvider.overrideWith(
          (ref) async => ReviewActions(gateway, () async {}),
        ),
      ],
    );
    c.read(settingsProvider.notifier)
      ..setLanguage(lang)
      ..setThemeMode(theme);
    await tester.pumpWidget(appFor(c));
    await settle(tester);
    final seed = (await tester.runAsync(() async {
      final r = await c.read(fiqhRepositoryProvider.future);
      final src = await r.addSource(title: 'مصدر اختبار', edition: 'ط1');
      final h = await r.addHadith(title: 'حديث اختبار', matn: 'متن اختبار');
      await r.addIsnad(
        hadithId: h.id,
        rawText: 'إسناد اختبار',
        chain: const [ChainLink(name: 'راو اختبار')],
        citation: Citation(src.id, page: '1'),
      );
      final i = await r.addIssue(title: 'مسألة اختبار', chapter: 'taharah');
      for (final school in [FiqhSchool.hanafi, FiqhSchool.maliki]) {
        await r.addPosition(
          issueId: i.id,
          school: school,
          position: 'قول اختبار',
          quotedText: 'نص منقول اختبار',
          citation: Citation(src.id, volume: '1', page: '2'),
        );
      }
      return (issue: i.id, hadith: h.id);
    }))!;
    c.read(isnadRefreshProvider.notifier).bump();
    final router = c.read(appRouterProvider);
    if (screen == 'hadith library') {
      router.push(AppRoutes.isnadHadith(seed.hadith));
      await settle(tester);
      router.routerDelegate.navigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => HadithLibraryScreen(hadithId: seed.hadith),
        ),
      );
    } else {
      router.push(_screens[screen]!(seed));
    }
    await settle(tester);
    if (screen == 'review log') {
      await tester.tap(find.byKey(const Key('review-tab-log')));
      await settle(tester);
    }
  }

  for (final screen in _screens.keys) {
    for (final (lang, theme) in [
      ('ar', ThemeMode.light),
      ('en', ThemeMode.dark),
    ]) {
      testWidgets(
        '$screen ($lang, ${theme.name}): tap targets, labels, contrast',
        (tester) async {
          final semantics = tester.ensureSemantics();
          await open(tester, screen, lang: lang, theme: theme);
          expect(tester.takeException(), isNull);
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          semantics.dispose();
        },
      );
    }

    testWidgets('$screen at 200% text: no overflow or clipping errors', (
      tester,
    ) async {
      await open(
        tester,
        screen,
        lang: 'ar',
        theme: ThemeMode.light,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -600));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }
}
