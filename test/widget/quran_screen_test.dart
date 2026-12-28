import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/quran/data/tanzil_quran.dart';
import 'package:athar/features/quran/presentation/quran_providers.dart';
import 'package:athar/features/research_search/data/external_link_launcher.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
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

Future<ProviderContainer> _open(
  WidgetTester tester, {
  String lang = 'ar',
  List<Override> overrides = const [],
  double textScale = 1,
  Override? quran,
}) async {
  usePhoneSize(tester);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final c = makeContainer(overrides: overrides, quran: quran);
  c.read(settingsProvider.notifier).setLanguage(lang);
  await tester.pumpWidget(appFor(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(AppRoutes.quran);
  await tester.pumpAndSettle();
  return c;
}

Future<void> _reveal(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(
    f,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Finder _inTile(int n, String text) =>
    find.descendant(of: find.byKey(Key('surah-$n')), matching: find.text(text));

void main() {
  testWidgets('الفهرس: 114 سورة من بيانات Tanzil بالعربية', (tester) async {
    await _open(tester);
    await _reveal(tester, find.byKey(const Key('surah-1')));
    for (var n = 1; n <= 114; n++) {
      expect(find.byKey(Key('surah-$n'), skipOffstage: false), findsOneWidget);
    }
    expect(find.text('الفاتحة'), findsOneWidget);
    expect(_inTile(1, 'مكية · عدد الآيات: 7'), findsOneWidget);
    await _reveal(tester, find.byKey(const Key('surah-2')));
    expect(_inTile(2, 'مدنية · عدد الآيات: 286'), findsOneWidget);
  });

  testWidgets('بالإنجليزية: الاسم اللاتيني والاسم العربي من البيانات', (
    tester,
  ) async {
    await _open(tester, lang: 'en');
    await _reveal(tester, find.byKey(const Key('surah-1')));
    expect(_inTile(1, 'Al-Faatiha'), findsOneWidget);
    expect(_inTile(1, 'الفاتحة'), findsOneWidget);
    expect(_inTile(1, 'Meccan · Verses: 7'), findsOneWidget);
  });

  testWidgets('لا يُعرض أي نص قرآني قبل اعتماد الخط العثماني', (tester) async {
    await _open(tester);
    await _reveal(tester, find.byKey(const Key('quran-awaits-font')));
    final quran = tanzilFromFiles();
    final shown = tester
        .widgetList<Text>(find.byType(Text, skipOffstage: false))
        .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
        .join('\n');
    for (final a in quran.ayahs.take(20)) {
      expect(shown.contains(a.text), isFalse, reason: a.key);
    }
    expect(
      find.byKey(const Key('quran-awaits-font'), skipOffstage: false),
      findsOneWidget,
    );
    expect(
      find.byType(InkWell).evaluate().where((e) {
        final key = (e.widget as InkWell).key;
        return key != null && key.toString().contains('surah');
      }),
      isEmpty,
    );
  });

  testWidgets('النسبة إلى Tanzil ورابطها الرسمي', (tester) async {
    final launcher = _FakeLauncher();
    await _open(
      tester,
      overrides: [externalLinkLauncherProvider.overrideWithValue(launcher)],
    );
    await _reveal(tester, find.byKey(const Key('quran-open-tanzil')));
    expect(find.textContaining('مشروع Tanzil'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quran-open-tanzil')));
    await tester.pumpAndSettle();
    expect(launcher.opened, [TanzilAssets.sourceUri]);
  });

  testWidgets('ملف تالف: رسالة خطأ ولا فهرس', (tester) async {
    await _open(
      tester,
      quran: quranTextProvider.overrideWith(
        (ref) async => throw const TanzilIntegrityError('test'),
      ),
    );
    await _reveal(tester, find.byKey(const Key('quran-index-error')));
    expect(find.byKey(const Key('quran-index-error')), findsOneWidget);
    expect(
      find.byKey(const Key('quran-surah-index'), skipOffstage: false),
      findsNothing,
    );
  });

  testWidgets('قارئ الشاشة: وصف كامل لكل سورة', (tester) async {
    final handle = tester.ensureSemantics();
    await _open(tester);
    await _reveal(tester, find.byKey(const Key('surah-1')));
    expect(
      find.bySemanticsLabel('سورة الفاتحة، رقم 1، مكية، عدد الآيات: 7'),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('تكبير الخط 200% بلا تجاوز', (tester) async {
    await _open(tester, textScale: 2);
    await _reveal(tester, find.byKey(const Key('surah-2')));
    expect(tester.takeException(), isNull);
  });

  testWidgets('المزود الحقيقي يقرأ الأصول المضمّنة ويتحقق منها', (
    tester,
  ) async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final quran = await tester.runAsync(() => c.read(quranTextProvider.future));
    expect(quran!.ayahs, hasLength(TanzilAssets.ayahCount));
  });
}
