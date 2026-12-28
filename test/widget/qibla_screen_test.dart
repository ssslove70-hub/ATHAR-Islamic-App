import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/prayer/presentation/prayer_settings_screen.dart';
import 'package:athar/features/qibla/domain/qibla_calculator.dart';
import 'package:athar/features/qibla/presentation/compass_dial.dart';
import 'package:athar/features/qibla/presentation/qibla_screens.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

// مواقع للاختبار فقط.
const _london = (lat: 51.5074, lon: -0.1278, zone: 'Europe/London');

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  String lang = 'en',
  ThemeMode mode = ThemeMode.light,
  ({double lat, double lon, String zone})? at = _london,
  String? label,
  double fontScale = 1,
  bool tablet = false,
}) async {
  tablet ? useTabletSize(tester) : usePhoneSize(tester);
  final c = makeContainer();
  final ctrl = c.read(settingsProvider.notifier)
    ..setLanguage(lang)
    ..setThemeMode(mode)
    ..setFontScale(fontScale);
  if (at != null) {
    ctrl.setPrayerLocation(
      latitude: at.lat,
      longitude: at.lon,
      timeZoneId: at.zone,
      label: label,
    );
  }
  await tester.pumpWidget(appFor(c));
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(AppRoutes.qibla);
  await tester.pumpAndSettle();
  return c;
}

/// يمرّر القائمة الكسولة لأعلى أو لأسفل حتى يُبنى [f] ويظهر.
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
    } on StateError {
      // لم يُعثر عليه في هذا الاتجاه؛ يُجرَّب الاتجاه الآخر.
    }
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

String _arabicDigits(String ascii) => ascii.split('').map((ch) {
  final d = int.tryParse(ch);
  if (d != null) return String.fromCharCode(0x0660 + d);
  return switch (ch) {
    '.' => '\u066B',
    ',' => '\u066C',
    _ => ch,
  };
}).join();

/// يمرّر إلى خانة القيمة (القائمة كسولة) ثم يقرأ نصها.
Future<String> _subtitle(WidgetTester tester, Key key) async {
  await _reveal(tester, find.byKey(key));
  final tile = tester.widget<ListTile>(
    find.descendant(of: find.byKey(key), matching: find.byType(ListTile)),
  );
  return (tile.subtitle! as Text).data!;
}

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  testWidgets(
    'بلا موقع: لا خط ولا قيم، وزر «حدّد الموقع» يفتح إعدادات المواقيت',
    (tester) async {
      await _pump(tester, at: null);
      expect(find.byKey(const Key('qibla-no-location')), findsOneWidget);
      expect(find.byKey(const Key('qibla-line')), findsNothing);
      expect(await _subtitle(tester, const Key('qibla-angle')), '—');
      expect(await _subtitle(tester, const Key('qibla-distance')), '—');
      expect(find.byKey(const Key('qibla-location')), findsNothing);
      await _reveal(tester, find.byKey(const Key('qibla-set-location')));
      await tester.tap(find.byKey(const Key('qibla-set-location')));
      await tester.pumpAndSettle();
      expect(find.byType(PrayerSettingsScreen), findsOneWidget);
    },
  );

  testWidgets('جاهز بالإنجليزية: الزاوية والاتجاه والمسافة من المحرك', (
    tester,
  ) async {
    await _pump(tester, label: 'London');
    final g = QiblaGeometry.of(_london.lat, _london.lon);
    expect(
      await _subtitle(tester, const Key('qibla-angle')),
      '${g.bearing.toStringAsFixed(1)}° from true north',
    );
    expect(await _subtitle(tester, const Key('qibla-direction')), 'South-east');
    final km = NumberFormat.decimalPattern('en')
        .format(roundedQiblaKm(g.distanceKm));
    expect(
      await _subtitle(tester, const Key('qibla-distance')),
      'About $km km',
    );
    await _reveal(tester, find.byType(CompassDial));
    final dial = tester.widget<CompassDial>(find.byType(CompassDial));
    expect(dial.qiblaBearing, g.bearing);
    expect(find.byKey(const Key('qibla-line')), findsOneWidget);
    await _reveal(tester, find.byKey(const Key('qibla-location')));
    expect(find.text('London'), findsOneWidget);
    expect(find.text('51.5074, -0.1278'), findsOneWidget);
  });

  testWidgets('جاهز بالعربية: أرقام عربية وفاصل عشري عربي', (tester) async {
    await _pump(tester, lang: 'ar');
    final g = QiblaGeometry.of(_london.lat, _london.lon);
    expect(
      await _subtitle(tester, const Key('qibla-angle')),
      '${_arabicDigits(g.bearing.toStringAsFixed(1))}° من الشمال الحقيقي',
    );
    expect(await _subtitle(tester, const Key('qibla-direction')), 'جنوب شرق');
    final km = _arabicDigits(
      NumberFormat.decimalPattern('en').format(roundedQiblaKm(g.distanceKm)),
    );
    expect(await _subtitle(tester, const Key('qibla-distance')), 'نحو $km كم');
    expect(tester.takeException(), isNull);
  });

  testWidgets('«غيّر الموقع» يفتح إعدادات المواقيت', (tester) async {
    await _pump(tester);
    final button = find.byKey(const Key('qibla-change-location'));
    await _reveal(tester, button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.byType(PrayerSettingsScreen), findsOneWidget);
    // الرجوع يعيد إلى شاشة القبلة.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(QiblaScreen), findsOneWidget);
    expect(find.byType(PrayerSettingsScreen), findsNothing);
  });

  testWidgets('عند الكعبة: رسالة، ولا خط ولا زاوية', (tester) async {
    await _pump(tester, at: (lat: 21.4225, lon: 39.8262, zone: 'Asia/Riyadh'));
    expect(find.byKey(const Key('qibla-at-kaaba')), findsOneWidget);
    expect(find.byKey(const Key('qibla-line')), findsNothing);
    expect(await _subtitle(tester, const Key('qibla-angle')), '—');
    expect(await _subtitle(tester, const Key('qibla-direction')), '—');
  });

  testWidgets('النقطة المقابلة: رسالة ومسافة، ولا خط ولا زاوية', (
    tester,
  ) async {
    await _pump(
      tester,
      at: (lat: -21.4225, lon: -140.1738, zone: 'Pacific/Tahiti'),
    );
    expect(find.byKey(const Key('qibla-antipode')), findsOneWidget);
    expect(find.byKey(const Key('qibla-line')), findsNothing);
    expect(await _subtitle(tester, const Key('qibla-angle')), '—');
    expect(
      await _subtitle(tester, const Key('qibla-distance')),
      'About 20,020 km',
    );
  });

  testWidgets('أبعد من 19,000 كم: تنبيه الحساسية مع الخط', (tester) async {
    await _pump(
      tester,
      at: (lat: -21.4225, lon: -132.1738, zone: 'Pacific/Pitcairn'),
    );
    expect(find.byKey(const Key('qibla-sensitive')), findsOneWidget);
    expect(find.byKey(const Key('qibla-line')), findsOneWidget);
  });

  testWidgets('بطاقتا «اتجاه محسوب» و«حدود الدقة» ظاهرتان في كل حالة', (
    tester,
  ) async {
    for (final at in [null, _london]) {
      await _pump(tester, at: at);
      expect(find.text('Calculated direction, not a live compass'), findsOne);
      await _reveal(tester, find.byKey(const Key('qibla-limits')));
      expect(find.textContaining('magnetic declination'), findsOneWidget);
      expect(find.textContaining('treated as a sphere'), findsOneWidget);
    }
  });

  testWidgets('قارئ الشاشة: وصف القرص بالزاوية والاتجاه، أو بلا خط', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    final g = QiblaGeometry.of(_london.lat, _london.lon);
    expect(
      find.bySemanticsLabel(
        'Static dial, true north at the top. Qibla line at '
        '${g.bearing.toStringAsFixed(1)} degrees, South-east.',
      ),
      findsOneWidget,
    );
    await _pump(tester, at: null);
    await _reveal(tester, find.byKey(const Key('compass-dial')));
    expect(
      find.bySemanticsLabel(RegExp('No qibla line without a location')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('أهداف اللمس والتسميات والتباين', (tester) async {
    final handle = tester.ensureSemantics();
    for (final mode in [ThemeMode.light, ThemeMode.dark]) {
      for (final at in [null, _london]) {
        await _pump(tester, mode: mode, at: at);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    }
    handle.dispose();
  });

  testWidgets('تكبير ×2 بالعربية دون تجاوز، حتى آخر الشاشة', (tester) async {
    await _pump(tester, lang: 'ar', fontScale: 2, label: 'لندن');
    final last = find.byKey(const Key('open-compass'));
    await _reveal(tester, last);
    expect(MediaQuery.textScalerOf(tester.element(last)).scale(10), 20);
    expect(tester.takeException(), isNull);
  });

  testWidgets('لوحي داكن بالعربية دون أخطاء', (tester) async {
    await _pump(tester, lang: 'ar', mode: ThemeMode.dark, tablet: true);
    expect(find.byType(QiblaScreen), findsOneWidget);
    expect(find.byKey(const Key('qibla-line')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
