import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/quran/domain/tafsir_source.dart';
import 'package:athar/features/quran/presentation/quran_providers.dart';
import 'package:athar/features/research_search/data/external_link_launcher.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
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

Future<ProviderContainer> _go(
  WidgetTester tester,
  String location, {
  String lang = 'ar',
  _FakeLauncher? launcher,
  double textScale = 1,
}) async {
  usePhoneSize(tester);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final c = makeContainer(
    overrides: [
      if (launcher != null)
        externalLinkLauncherProvider.overrideWithValue(launcher),
    ],
  );
  c.read(settingsProvider.notifier).setLanguage(lang);
  await tester.pumpWidget(appFor(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(location);
  await tester.pumpAndSettle();
  return c;
}

String _identity(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('ayah-identity'))).data!;

String _key(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('ayah-key'))).data!;

/// يمرر القائمة حتى يظهر العنصر كاملًا فوق شريط التنقل، ثم يضغطه.
Future<void> _tap(WidgetTester tester, String key) async {
  await _bringIntoView(tester, find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

/// القائمة الرأسية للصفحة، لا شرائط الاختيار الأفقية.
final _vertical = find
    .byWidgetPredicate(
      (w) =>
          w is Scrollable &&
          axisDirectionToAxis(w.axisDirection) == Axis.vertical,
    )
    .last;

Future<void> _bringIntoView(WidgetTester tester, Finder f) async {
  final height = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  for (var i = 0; i < 60; i++) {
    if (f.evaluate().isNotEmpty) {
      final r = tester.getRect(f);
      if (r.top >= 56 && r.bottom <= height - 96) return;
      final delta = r.top < 56 ? 200.0 : -200.0;
      await tester.drag(_vertical, Offset(0, delta));
    } else {
      await tester.drag(_vertical, const Offset(0, -300));
    }
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('من الفهرس إلى السورة بالضغط على اسمها', (tester) async {
    final c = await _go(tester, AppRoutes.quran);
    final tile = find.byKey(const Key('surah-2'));
    await _bringIntoView(tester, tile);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(_identity(tester), 'سورة البقرة، الآية 1');
    expect(_key(tester), '2:1');
    expect(c.read(quranSessionPositionProvider)?.key, '2:1');
  });

  testWidgets('التالي والسابق والعبور بين السور', (tester) async {
    await _go(tester, AppRoutes.quranSurah(1, ayah: 7));
    expect(_key(tester), '1:7');
    await _tap(tester, 'ayah-next');
    expect(_key(tester), '2:1');
    expect(find.text('البقرة'), findsWidgets);
    await _tap(tester, 'ayah-prev');
    expect(_key(tester), '1:7');
    await _go(tester, AppRoutes.quranSurah(1));
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('ayah-prev')))
          .onPressed,
      isNull,
    );
    await _go(tester, AppRoutes.quranSurah(114, ayah: 6));
    expect(
      tester
          .widget<OutlinedButton>(find.byKey(const Key('ayah-next')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('اختيار رقم الآية من القائمة', (tester) async {
    final c = await _go(tester, AppRoutes.quranSurah(2));
    await _tap(tester, 'ayah-choose');
    final pick = find.byKey(const Key('pick-ayah-255'));
    await tester.scrollUntilVisible(
      pick,
      200,
      scrollable: find.descendant(
        of: find.byKey(const Key('ayah-picker')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(pick);
    await tester.pumpAndSettle();
    expect(_key(tester), '2:255');
    expect(_identity(tester), 'سورة البقرة، الآية 255');
    expect(c.read(quranSessionPositionProvider)?.key, '2:255');
  });

  testWidgets('روابط غير صالحة: سورة خارج النطاق، وآية تبدأ من الأولى', (
    tester,
  ) async {
    await _go(tester, '/quran/surah/115');
    expect(find.byKey(const Key('reader-not-found')), findsOneWidget);
    await _go(tester, AppRoutes.quranSurah(1, ayah: 99));
    expect(_key(tester), '1:1');
  });

  testWidgets('لا يُعرض نص الآية قبل اعتماد الخط، ولا بخط بديل', (
    tester,
  ) async {
    await _go(tester, AppRoutes.quranSurah(2, ayah: 255));
    expect(find.byKey(const Key('ayah-text-awaits-font')), findsOneWidget);
    expect(find.byKey(const Key('ayah-text')), findsNothing);
    final text = tanzilFromFiles().ayahs
        .firstWhere((a) => a.key == '2:255')
        .text;
    expect(find.textContaining(text.substring(0, 20)), findsNothing);
  });

  testWidgets('التفسير: المصدر وناشره ورابط رسمي، دون نص مضمّن', (
    tester,
  ) async {
    final launcher = _FakeLauncher();
    await _go(tester, AppRoutes.quranSurah(2, ayah: 255), launcher: launcher);
    final card = find.byKey(const Key('tafsir-card'));
    await tester.ensureVisible(card);
    expect(
      find.descendant(
        of: card,
        matching: find.text('التفسير المختصر للآية 2:255'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text('المختصر في تفسير القرآن الكريم'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('tafsir-not-bundled')), findsOneWidget);
    expect(MukhtasarTafsir.textLicensed, isFalse);
    await _tap(tester, 'tafsir-open-official');
    expect(launcher.opened, [MukhtasarTafsir.officialSite]);
  });

  testWidgets('الاستماع: الحصري المجوّد أولًا، ولا تشغيل قبل طلب المستخدم', (
    tester,
  ) async {
    await _go(tester, AppRoutes.quranSurah(1));
    final card = find.byKey(const Key('recitation-player'));
    await _bringIntoView(tester, card);
    expect(card, findsOneWidget);
    expect(
      find.descendant(
        of: card,
        matching: find.text('محمود خليل الحصري — مجود'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('recitation-now')), findsNothing);
  });

  testWidgets('متابعة القراءة في الفهرس تعيد إلى الموضع نفسه', (tester) async {
    final c = await _go(tester, AppRoutes.quranSurah(18, ayah: 10));
    c.read(appRouterProvider).go(AppRoutes.quran);
    await tester.pumpAndSettle();
    final cont = find.byKey(const Key('quran-continue'));
    await _bringIntoView(tester, cont);
    expect(cont, findsOneWidget);
    expect(
      find.descendant(
        of: cont,
        matching: find.textContaining('سورة الكهف، الآية 10'),
      ),
      findsOneWidget,
    );
    await tester.tap(cont);
    await tester.pumpAndSettle();
    expect(_key(tester), '18:10');
  });

  testWidgets('بالإنجليزية وبتكبير الخط 200% على الهاتف واللوحي', (
    tester,
  ) async {
    await _go(
      tester,
      AppRoutes.quranSurah(2, ayah: 255),
      lang: 'en',
      textScale: 2,
    );
    expect(_identity(tester), 'Surah Al-Baqara, verse 255');
    expect(tester.takeException(), isNull);
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_key(tester), '2:255');
  });
}
