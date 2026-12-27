import 'package:athar/app.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/clock/presentation/clock_providers.dart';
import 'package:athar/features/prayer/domain/calculation_method.dart';
import 'package:athar/features/prayer/domain/high_latitude_rule.dart';
import 'package:athar/features/prayer/domain/madhab.dart';
import 'package:athar/features/prayer/domain/prayer_location.dart';
import 'package:athar/features/prayer/domain/prayer_settings.dart';
import 'package:athar/features/prayer/domain/prayer_times.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  String lang = 'en',
  ThemeMode mode = ThemeMode.light,
  bool tablet = false,
  double fontScale = 1,
  void Function(SettingsController)? setup,
}) async {
  tablet ? useTabletSize(tester) : usePhoneSize(tester);
  final c = ProviderContainer(
    overrides: [
      clockTickProvider.overrideWith((ref) => Stream.value(fixedNow)),
    ],
  );
  addTearDown(c.dispose);
  final ctrl = c.read(settingsProvider.notifier)
    ..setLanguage(lang)
    ..setThemeMode(mode)
    ..setFontScale(fontScale);
  setup?.call(ctrl);
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const AtharApp()),
  );
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(AppRoutes.prayerSettings);
  await tester.pumpAndSettle();
  return c;
}

Future<void> _reveal(WidgetTester tester, Finder f) async {
  final scrollable = find.byType(Scrollable).first;
  for (final delta in const [300.0, -300.0]) {
    if (f.evaluate().isNotEmpty) break;
    try {
      await tester.scrollUntilVisible(
        f,
        delta,
        scrollable: scrollable,
        maxScrolls: 80,
      );
    } catch (_) {}
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await _reveal(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  final f = find.byKey(Key(key), skipOffstage: false);
  await _reveal(tester, f);
  await tester.enterText(f, text);
  await tester.pump();
}

PrayerSettings _prayer(ProviderContainer c) => c.read(settingsProvider).prayer;

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  testWidgets('لا شيء مختار ابتداءً، والحقول فارغة، وتنبيه عدم الحفظ ظاهر', (
    tester,
  ) async {
    final c = await _pump(tester);
    expect(_prayer(c), const PrayerSettings());
    expect(find.byKey(const Key('prayer-settings-not-saved')), findsOneWidget);
    for (final key in [
      'prayer-location-label',
      'prayer-location-latitude',
      'prayer-location-longitude',
      'prayer-location-zone',
    ]) {
      final f = find.byKey(Key(key), skipOffstage: false);
      await _reveal(tester, f);
      expect(
        tester.widget<TextField>(f).controller!.text,
        isEmpty,
        reason: key,
      );
    }
  });

  testWidgets('الطرق الـ 12 كلها ظاهرة، ولكل منها وسم توثيقها', (tester) async {
    await _pump(tester);
    final labels = {
      ReferenceLevel.officialTable: 'official body',
      ReferenceLevel.unofficialSource: 'unofficial source',
      ReferenceLevel.none: 'No reference table',
    };
    for (final m in CalculationMethod.values) {
      final tile = find.byKey(
        Key('prayer-method-${m.id}'),
        skipOffstage: false,
      );
      await _reveal(tester, tile);
      final rich = find.descendant(of: tile, matching: find.byType(RichText));
      final text = tester
          .widgetList<RichText>(rich)
          .map((r) => r.text.toPlainText())
          .join(' ');
      expect(text, contains(labels[m.referenceLevel]!), reason: m.id);
    }
  });

  testWidgets('اختيار الطريقة والعصر', (tester) async {
    final c = await _pump(tester);
    await _tap(
      tester,
      find.byKey(const Key('prayer-method-qatar'), skipOffstage: false),
    );
    expect(_prayer(c).methodId, 'qatar');
    await _tap(tester, find.text('Hanafi: shadow twice the length'));
    expect(_prayer(c).madhab, AsrMadhab.hanafi);
  });

  testWidgets('حفظ موقع صالح بأرقام عربية-هندية واختيار المنطقة من البحث', (
    tester,
  ) async {
    final c = await _pump(
      tester,
      lang: 'ar',
      setup: (ctrl) => ctrl.setTimeZone('Europe/London'),
    );
    await _enter(tester, 'prayer-location-label', 'غزة');
    await _enter(tester, 'prayer-location-latitude', '٣١٫٥٠١٧');
    await _enter(tester, 'prayer-location-longitude', '٣٤٫٤٦٦٨');
    await _enter(tester, 'prayer-location-zone', 'gaza');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Asia/Gaza').last);
    await tester.pumpAndSettle();
    await _tap(
      tester,
      find.byKey(const Key('prayer-location-save'), skipOffstage: false),
    );
    expect(
      _prayer(c).location,
      PrayerLocation(
        latitude: 31.5017,
        longitude: 34.4668,
        timeZoneId: 'Asia/Gaza',
        label: 'غزة',
      ),
    );
    expect(
      c.read(settingsProvider).timeZoneId,
      'Europe/London',
      reason: 'the clock zone stays as it was',
    );
  });

  testWidgets('رفض المدخلات غير الصالحة برسائل مترجمة دون حفظ', (tester) async {
    final c = await _pump(tester);
    await _enter(tester, 'prayer-location-latitude', '91');
    await _enter(tester, 'prayer-location-longitude', 'abc');
    await _enter(tester, 'prayer-location-zone', 'Mars/Olympus');
    await _tap(
      tester,
      find.byKey(const Key('prayer-location-save'), skipOffstage: false),
    );
    expect(_prayer(c).location, isNull);
    await _reveal(
      tester,
      find.text('Enter a number from -90 to 90', skipOffstage: false),
    );
    expect(find.text('Enter a number from -180 to 180'), findsOneWidget);
    expect(find.text('Choose a time zone from the list'), findsOneWidget);
  });

  testWidgets('مسح الموقع يفرغ الحقول ويزيله من الإعدادات', (tester) async {
    final c = await _pump(
      tester,
      setup: (ctrl) => ctrl.setPrayerLocation(
        latitude: 21.4225,
        longitude: 39.8262,
        timeZoneId: 'Asia/Riyadh',
        label: 'Makkah',
      ),
    );
    final lat = find.byKey(
      const Key('prayer-location-latitude'),
      skipOffstage: false,
    );
    await _reveal(tester, lat);
    expect(tester.widget<TextField>(lat).controller!.text, '21.4225');
    await _tap(
      tester,
      find.byKey(const Key('prayer-location-clear'), skipOffstage: false),
    );
    expect(_prayer(c).location, isNull);
    await _reveal(tester, lat);
    expect(tester.widget<TextField>(lat).controller!.text, isEmpty);
    final zone = find.byKey(
      const Key('prayer-location-zone'),
      skipOffstage: false,
    );
    await _reveal(tester, zone);
    expect(tester.widget<TextField>(zone).controller!.text, isEmpty);
  });

  testWidgets('التعديلات: −/+ ومقيدة عند ±30 والأزرار تتعطل عند الحد', (
    tester,
  ) async {
    final c = await _pump(
      tester,
      setup: (ctrl) => ctrl.setPrayerAdjustment(Prayer.isha, 29),
    );
    final plus = find.byKey(
      const Key('prayer-adjust-isha-plus'),
      skipOffstage: false,
    );
    await _tap(tester, plus);
    expect(_prayer(c).adjustments.isha, 30);
    expect(tester.widget<IconButton>(plus).onPressed, isNull);
    await _tap(
      tester,
      find.byKey(const Key('prayer-adjust-fajr-minus'), skipOffstage: false),
    );
    expect(_prayer(c).adjustments.fajr, -1);
    expect(find.text('+30'), findsOneWidget);
  });

  testWidgets('قسم خطوط العرض العالية يظهر فوق 48° فقط', (tester) async {
    await _pump(tester);
    expect(
      find.byKey(const Key('prayer-high-latitude'), skipOffstage: false),
      findsNothing,
    );
    final c = await _pump(
      tester,
      setup: (ctrl) => ctrl.setPrayerLocation(
        latitude: 59.91,
        longitude: 10.75,
        timeZoneId: 'Europe/Oslo',
      ),
    );
    final section = find.byKey(
      const Key('prayer-high-latitude'),
      skipOffstage: false,
    );
    await _reveal(tester, section);
    await _tap(tester, find.text('Twilight angle'));
    expect(_prayer(c).highLatitudeRule, HighLatitudeRule.twilightAngle);
    await _tap(tester, find.text('Automatic (recommended)'));
    expect(_prayer(c).highLatitudeRule, isNull);
  });

  testWidgets('إعادة الضبط تعيد كل إعدادات الصلاة فقط', (tester) async {
    final c = await _pump(
      tester,
      lang: 'ar',
      setup: (ctrl) => ctrl
        ..setPrayerMethod('dubai')
        ..setUse24HourClock(true),
    );
    await _tap(
      tester,
      find.byKey(const Key('prayer-reset'), skipOffstage: false),
    );
    expect(_prayer(c), const PrayerSettings());
    expect(c.read(settingsProvider).use24HourClock, isTrue);
    expect(c.read(settingsProvider).languageCode, 'ar');
  });

  testWidgets('أهداف اللمس والتسميات', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await _reveal(
      tester,
      find.byKey(const Key('prayer-adjust-isha-plus'), skipOffstage: false),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    expect(
      tester
          .getSemantics(find.byKey(const Key('prayer-adjust-isha-plus')))
          .getSemanticsData()
          .tooltip,
      'Add a minute to Isha',
    );
    handle.dispose();
  });

  testWidgets('تكبير ×2 بالعربية والإنجليزية دون تجاوز', (tester) async {
    for (final lang in ['ar', 'en']) {
      await _pump(tester, lang: lang, fontScale: 2);
      await _reveal(
        tester,
        find.byKey(const Key('prayer-reset'), skipOffstage: false),
      );
      expect(tester.takeException(), isNull, reason: lang);
    }
  });

  testWidgets('اللوحي: عمودان', (tester) async {
    await _pump(tester, tablet: true);
    final method = tester.getTopLeft(
      find.byKey(const Key('prayer-method-muslim_world_league')),
    );
    final label = tester.getTopLeft(
      find.byKey(const Key('prayer-location-label')),
    );
    expect((method.dx - label.dx).abs(), greaterThan(200));
    expect(tester.takeException(), isNull);
  });
}
