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

// أسماء اختبار محايدة؛ لا إسناد ولا ترجمة حقيقية.
Future<({String hadith, Map<String, String> n})> _seed(
  IsnadRepository r,
) async {
  final src = await r.addSource(title: 'مصدر اختبار');
  final n = <String, String>{};
  for (final k in ['أ', 'ب', 'ت', 'ث', 'م', 'س']) {
    n[k] = (await r.addNarrator(name: 'راوي $k')).id;
  }
  final h = await r.addHadith(title: 'حديث اختبار', matn: 'نص اختبار');
  for (final path in [
    ['أ', 'ت', 'م', 'س'],
    ['ب', 'ث', 'م', 'س'],
  ]) {
    await r.addIsnad(
      hadithId: h.id,
      citation: Citation(src.id, page: '1'),
      rawText: 'حدثنا ${path.map((k) => 'راوي $k').join(' عن ')}',
      chain: [
        for (final k in path)
          ChainLink(name: 'راوي $k', form: 'عن', narratorId: n[k]),
      ],
    );
  }
  return (hadith: h.id, n: n);
}

/// استعلامات Drift تكتمل بوقت حقيقي لا بالوقت المزيف للاختبار: نمنحها
/// وقتًا حقيقيًا ثم نكمل الرسوم حتى تستقر الشاشة.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 40; i++) {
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

  Future<(ProviderContainer, ({String hadith, Map<String, String> n}))> setup(
    WidgetTester tester, {
    bool seed = true,
    String lang = 'ar',
    ThemeMode theme = ThemeMode.light,
  }) async {
    usePhoneSize(tester);
    final db = AtharDatabase(NativeDatabase.memory());
    // يُسجل قبل الحاوية فيعمل بعد التخلص منها (ترتيب عكسي).
    addTearDown(() => tester.runAsync(db.close));
    final c = makeContainer(
      overrides: [atharDatabaseProvider.overrideWithValue(db)],
    );
    c.read(settingsProvider.notifier)
      ..setLanguage(lang)
      ..setThemeMode(theme);
    final data = await tester
        .runAsync<({String hadith, Map<String, String> n})>(() async {
          final r = await c.read(isnadRepositoryProvider.future);
          if (!seed) return (hadith: '', n: <String, String>{});
          return _seed(r);
        });
    await tester.pumpWidget(appFor(c));
    await settle(tester);
    return (c, data!);
  }

  testWidgets('من قسم الحديث إلى الشجرة ثم الطرق والشبكة والراوي', (
    tester,
  ) async {
    final (c, s) = await setup(tester);
    final router = c.read(appRouterProvider);
    router.go(AppRoutes.scienceSection('hadith'));
    await settle(tester);
    await tester.tap(find.byKey(const Key('science-isnad-tree')));
    await settle(tester);
    expect(find.text('حديث اختبار'), findsOneWidget);

    await tester.tap(find.text('حديث اختبار'));
    await settle(tester);
    expect(find.text('الطريق 1'), findsOneWidget);
    expect(find.text('الطريق 2'), findsOneWidget);

    // توسيع الطريق يعرض الرواة مرتبين.
    await tester.tap(find.text('الطريق 1'));
    await settle(tester);
    expect(find.text('راوي م'), findsOneWidget);

    await tester.tap(find.text('الشبكة'));
    await settle(tester);
    final madar = find.byKey(Key('isnad-node-${s.n['م']}'));
    expect(madar, findsOneWidget);
    await tester.tap(madar);
    await settle(tester);
    expect(find.text('شيوخه في الأسانيد'), findsOneWidget);
    expect(find.byKey(Key('isnad-person-${s.n['س']}')), findsOneWidget);
    expect(find.byKey(Key('isnad-person-${s.n['ت']}')), findsOneWidget);
    expect(find.text('حديث اختبار'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('المدار: المرشح الآلي معلّم «غير معتمد»', (tester) async {
    final (c, s) = await setup(tester);
    c.read(appRouterProvider).go(AppRoutes.isnadHadith(s.hadith));
    await settle(tester);
    await tester.tap(find.text('المدار'));
    await settle(tester);
    expect(find.byKey(Key('isnad-candidate-${s.n['م']}')), findsOneWidget);
    expect(find.text('اقتراح آلي — غير معتمد'), findsWidgets);
    expect(find.textContaining('لا يعني حكمًا'), findsOneWidget);
  });

  testWidgets('إدخال حديث من النموذج يحفظه مسودة ويعرضه', (tester) async {
    final (c, _) = await setup(tester, seed: false);
    final router = c.read(appRouterProvider);
    router.go(AppRoutes.isnad);
    await settle(tester);
    expect(find.text('لا أحاديث بعد'), findsOneWidget);
    router.push(AppRoutes.isnadNewHadith);
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('isnad-hadith-title')),
      'عنوان جديد',
    );
    await tester.enterText(
      find.byKey(const Key('isnad-hadith-matn')),
      'متن اختبار',
    );
    await tester.tap(find.byKey(const Key('isnad-save')));
    await settle(tester);
    expect(find.text('عنوان جديد'), findsOneWidget);
    expect(find.text('مسودة'), findsOneWidget);
  });

  testWidgets('الاستيراد: تقرير قبل الحفظ، ولا حفظ مع خطأ، ثم مسودات', (
    tester,
  ) async {
    final (c, _) = await setup(tester, seed: false);
    final router = c.read(appRouterProvider);
    router.go(AppRoutes.isnad);
    await settle(tester);
    await tester.tap(find.byKey(const Key('isnad-add-menu')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('isnad-open-import')));
    await settle(tester);

    // ملف بلا عزو للطريق: أخطاء، وزر الحفظ معطل.
    await tester.enterText(
      find.byKey(const Key('isnad-import-text')),
      '{"format":"athar.isnad.import","version":1,'
      '"hadiths":[{"ref":"h1","title":"حديث مستورد","matn":"نص اختبار"}],'
      '"isnads":[{"ref":"i1","hadith":"h1","rawText":"نص","chain":[{"name":"راوي أ"}]}]}',
    );
    await tester.tap(find.byKey(const Key('isnad-import-check')));
    await settle(tester);
    expect(find.textContaining('لن يُحفظ منه شيء'), findsOneWidget);
    expect(find.text('isnads[0].citation'), findsOneWidget);
    final apply = find.byKey(const Key('isnad-import-apply'));
    await tester.ensureVisible(apply);
    await tester.pumpAndSettle();
    await tester.tap(apply);
    await settle(tester);
    expect(find.byKey(const Key('isnad-import-done')), findsNothing);

    await tester.enterText(
      find.byKey(const Key('isnad-import-text')),
      '{"format":"athar.isnad.import","version":1,"label":"ملف اختبار",'
      '"sources":[{"ref":"s1","title":"مصدر اختبار"}],'
      '"hadiths":[{"ref":"h1","title":"حديث مستورد","matn":"نص اختبار"}],'
      '"isnads":[{"ref":"i1","hadith":"h1","citation":{"source":"s1","page":"1"},'
      '"rawText":"نص إسناد اختبار","chain":[{"name":"راوي أ"}]}]}',
    );
    await tester.tap(find.byKey(const Key('isnad-import-check')));
    await settle(tester);
    expect(find.byKey(const Key('isnad-import-verdict')), findsOneWidget);
    expect(find.textContaining('جاهز للحفظ مسودات'), findsOneWidget);
    await tester.ensureVisible(apply);
    await tester.pumpAndSettle();
    await tester.tap(apply);
    await settle(tester);
    expect(find.byKey(const Key('isnad-import-done')), findsOneWidget);

    router.go(AppRoutes.isnad);
    await settle(tester);
    expect(find.text('حديث مستورد'), findsOneWidget);
    expect(find.text('مسودة'), findsOneWidget);
  });

  for (final (lang, theme) in [
    ('en', ThemeMode.dark),
    ('ar', ThemeMode.dark),
  ]) {
    testWidgets('كل شاشات الوحدة بلا أخطاء: $lang، ${theme.name}', (
      tester,
    ) async {
      final (c, s) = await setup(tester, lang: lang, theme: theme);
      final router = c.read(appRouterProvider);
      for (final r in [
        AppRoutes.isnad,
        AppRoutes.isnadHadith(s.hadith),
        AppRoutes.isnadNarrator(s.n['م']!),
        AppRoutes.isnadNewHadith,
        AppRoutes.isnadNewNarrator,
        AppRoutes.isnadNewSource,
        AppRoutes.isnadAddIsnad(s.hadith),
        AppRoutes.isnadAddMadar(s.hadith),
        AppRoutes.isnadImport,
      ]) {
        router.go(r);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: r);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold).last)),
          lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          reason: r,
        );
      }
    });
  }
}
