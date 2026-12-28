import 'package:athar/app.dart';
import 'package:athar/core/router/app_router.dart';
import 'package:athar/core/theme/app_theme.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/clock/presentation/clock_providers.dart';
import 'package:athar/features/prayer/domain/calculation_method.dart';
import 'package:athar/features/prayer/domain/prayer_calculator.dart';
import 'package:athar/features/prayer/domain/prayer_times.dart';
import 'package:athar/features/prayer/presentation/prayer_settings_screen.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';

import 'dart:ui' show Tristate;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

// موقع للاختبار فقط: مكة، Asia/Riyadh. fixedNow = 12:00 بتوقيت الرياض.
const _lat = 21.427009;
const _lon = 39.828685;

Future<ProviderContainer> _pump(
  WidgetTester tester, {
  String route = AppRoutes.prayer,
  String lang = 'en',
  ThemeMode mode = ThemeMode.light,
  bool configure = true,
  bool tablet = false,
  bool use24 = false,
  double fontScale = 1,
  DateTime? now,
  double lat = _lat,
  double lon = _lon,
  String zone = 'Asia/Riyadh',
  String method = 'umm_al_qura',
}) async {
  tablet ? useTabletSize(tester) : usePhoneSize(tester);
  final c = ProviderContainer(
    overrides: [
      clockTickProvider.overrideWith((ref) => Stream.value(now ?? fixedNow)),
    ],
  );
  addTearDown(c.dispose);
  final ctrl = c.read(settingsProvider.notifier)
    ..setLanguage(lang)
    ..setThemeMode(mode)
    ..setUse24HourClock(use24)
    ..setFontScale(fontScale);
  if (configure) {
    ctrl
      ..setPrayerMethod(method)
      ..setPrayerLocation(latitude: lat, longitude: lon, timeZoneId: zone);
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(container: c, child: const AtharApp()),
  );
  await tester.pumpAndSettle();
  c.read(appRouterProvider).go(route);
  await tester.pumpAndSettle();
  return c;
}

/// الوقت كما يجب أن يظهر بالإنجليزية في منطقة الرياض.
String _expectedEn(DateTime utc, {bool use24 = false}) {
  final local = TimeZoneService.inZone(utc, 'Asia/Riyadh');
  return use24
      ? DateFormat('HH:mm', 'en').format(local)
      : '${DateFormat('hh:mm', 'en').format(local)} '
            '${DateFormat('a', 'en').format(local)}';
}

PrayerTimes _today() => PrayerCalculator(
  latitude: _lat,
  longitude: _lon,
  method: CalculationMethod.ummAlQura,
).timesFor(DateTime.utc(2024, 3, 11))!;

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

final _timeLike = RegExp(r'[0-9٠-٩]{1,2}:[0-9٠-٩]{2}');

Iterable<String> _texts(WidgetTester tester, [Finder? within]) => tester
    .widgetList<Text>(
      within == null
          ? find.byType(Text)
          : find.descendant(of: within, matching: find.byType(Text)),
    )
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');

String _richText(WidgetTester tester, Finder f) =>
    tester.widget<Text>(f).textSpan!.toPlainText();

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  group('قبل الإعداد', () {
    for (final lang in ['ar', 'en']) {
      testWidgets('$lang: الشاشة والبطاقة بلا أي وقت', (tester) async {
        await _pump(tester, lang: lang, configure: false);
        expect(_texts(tester).where(_timeLike.hasMatch), isEmpty);
        expect(find.byKey(const Key('prayer-open-settings')), findsOneWidget);

        await _pump(
          tester,
          lang: lang,
          configure: false,
          route: AppRoutes.home,
        );
        final card = find.byKey(const Key('prayer-card'));
        expect(_texts(tester, card).where(_timeLike.hasMatch), isEmpty);
      });
    }

    testWidgets('زر الإعداد يفتح إعدادات المواقيت', (tester) async {
      await _pump(tester, configure: false);
      await tester.tap(find.byKey(const Key('prayer-open-settings')));
      await tester.pumpAndSettle();
      expect(find.byType(PrayerSettingsScreen), findsOneWidget);
    });
  });

  group('بعد الإعداد (مكة، أم القرى، 2024-03-11 12:00 بتوقيت الرياض)', () {
    testWidgets('الأوقات الست مطابقة للمحرك بنظام 12 ساعة', (tester) async {
      await _pump(tester);
      final today = _today();
      for (final p in Prayer.values) {
        final row = find.byKey(
          Key('prayer-row-${p.name}'),
          skipOffstage: false,
        );
        await _reveal(tester, row);
        expect(
          _texts(tester, row),
          contains(_expectedEn(today.timeOf(p))),
          reason: '$p',
        );
      }
    });

    testWidgets('نظام 24 ساعة يغير التنسيق', (tester) async {
      await _pump(tester, use24: true);
      final row = find.byKey(
        const Key('prayer-row-maghrib'),
        skipOffstage: false,
      );
      await _reveal(tester, row);
      expect(
        _texts(tester, row),
        contains(_expectedEn(_today().maghrib, use24: true)),
      );
    });

    testWidgets('القادمة الظهر، والمتبقي يطابق الفرق، والحالية الشروق مميزة', (
      tester,
    ) async {
      await _pump(tester);
      final today = _today();
      final remaining = today.dhuhr.difference(fixedNow);
      final h = remaining.inHours;
      final m = (remaining.inMinutes % 60).toString().padLeft(2, '0');
      final s = (remaining.inSeconds % 60).toString().padLeft(2, '0');
      expect(
        tester
            .widgetList<Text>(find.byKey(const Key('prayer-remaining')))
            .first
            .data,
        'in $h:$m:$s',
      );
      expect(find.text('Dhuhr'), findsWidgets);
      final sunrise = find.byKey(const Key('prayer-row-sunrise'));
      expect(
        tester
            .widget<ListTile>(
              find.descendant(of: sunrise, matching: find.byType(ListTile)),
            )
            .selected,
        isTrue,
      );
    });

    testWidgets('الطريقة ووسم توثيقها وملاحظة رمضان وتنبيه عدم الحفظ', (
      tester,
    ) async {
      await _pump(tester);
      final ref = find.byKey(
        const Key('prayer-method-reference'),
        skipOffstage: false,
      );
      await _reveal(tester, ref);
      final text = _richText(tester, ref);
      expect(text, contains('official body'));
      expect(text, contains('120 minutes in Ramadan are not applied'));
      expect(find.text('Umm al-Qura, Makkah'), findsOneWidget);
      await _reveal(
        tester,
        find.byKey(const Key('prayer-not-saved'), skipOffstage: false),
      );
      expect(find.textContaining('Time zone: Asia/Riyadh'), findsOneWidget);
    });

    testWidgets('طريقة بلا جدول مرجعي يظهر تنبيهها', (tester) async {
      await _pump(tester, method: 'egyptian');
      final ref = find.byKey(
        const Key('prayer-method-reference'),
        skipOffstage: false,
      );
      await _reveal(tester, ref);
      expect(_richText(tester, ref), contains('No reference table'));
    });

    testWidgets('بطاقة الرئيسية: القادمة وأوقات حقيقية والمؤشر على الحالية', (
      tester,
    ) async {
      await _pump(tester, route: AppRoutes.home);
      final card = find.byKey(const Key('prayer-card'));
      await _reveal(tester, card);
      expect(_texts(tester, card), contains(_expectedEn(_today().dhuhr)));
      expect(find.byKey(const Key('prayer-timeline-current')), findsOneWidget);
    });

    testWidgets('بعد العشاء: القادمة فجر الغد', (tester) async {
      await _pump(tester, now: DateTime.utc(2024, 3, 11, 20));
      final tomorrow = PrayerCalculator(
        latitude: _lat,
        longitude: _lon,
        method: CalculationMethod.ummAlQura,
      ).timesFor(DateTime.utc(2024, 3, 12))!;
      expect(find.text('Fajr (tomorrow)'), findsOneWidget);
      expect(find.text(_expectedEn(tomorrow.fajr)), findsWidgets);
    });
  });

  testWidgets('داخل الدائرة القطبية صيفًا: غير متاح بلا أوقات', (tester) async {
    await _pump(
      tester,
      now: DateTime.utc(2026, 6, 21, 10),
      method: 'muslim_world_league',
      lat: 69.6492,
      lon: 18.9553,
      zone: 'Europe/Oslo',
    );
    expect(find.text("Prayer times can't be calculated today"), findsOneWidget);
    expect(_texts(tester).where(_timeLike.hasMatch), isEmpty);
  });

  group('الاتجاه والمظهر', () {
    for (final lang in ['ar', 'en']) {
      for (final mode in [ThemeMode.light, ThemeMode.dark]) {
        testWidgets('$lang ${mode.name}', (tester) async {
          await _pump(tester, lang: lang, mode: mode);
          final row = find.byKey(const Key('prayer-row-fajr'));
          expect(
            Directionality.of(tester.element(row)),
            lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          );
          final scheme = Theme.of(tester.element(row)).colorScheme;
          final expected = mode == ThemeMode.dark
              ? AppTheme.dark().colorScheme
              : AppTheme.light().colorScheme;
          expect(scheme.primary, expected.primary);
          // الأيقونة في بداية السطر حسب الاتجاه.
          final icon = tester.getCenter(
            find.descendant(of: row, matching: find.byType(Icon)).first,
          );
          final title = tester.getCenter(
            find.descendant(
              of: row,
              matching: find.text(lang == 'ar' ? 'الفجر' : 'Fajr'),
            ),
          );
          expect(
            lang == 'ar' ? icon.dx > title.dx : icon.dx < title.dx,
            isTrue,
          );
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('قارئ الشاشة: صف كل وقت، والقادمة جملة واحدة', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    final today = _today();
    final fajr = find.byKey(const Key('prayer-row-fajr'));
    expect(tester.getSemantics(fajr).label, 'Fajr, ${_expectedEn(today.fajr)}');
    final sunrise = find.byKey(const Key('prayer-row-sunrise'));
    expect(tester.getSemantics(sunrise).label, contains('current'));
    expect(
      tester
          .getSemantics(sunrise)
          .getSemanticsData()
          .flagsCollection
          .isSelected,
      Tristate.isTrue,
    );
    final summary = find.bySemanticsLabel(RegExp(r'^Next prayer Dhuhr at '));
    expect(summary, findsOneWidget);
    handle.dispose();
  });

  testWidgets('أهداف اللمس والتسميات', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await _pump(tester, configure: false);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('تكبير ×2 دون تجاوز للحدود، بالعربية', (tester) async {
    await _pump(tester, lang: 'ar', fontScale: 2);
    final row = find.byKey(const Key('prayer-row-isha'), skipOffstage: false);
    await _reveal(tester, row);
    expect(MediaQuery.textScalerOf(tester.element(row)).scale(10), 20);
    expect(tester.takeException(), isNull);
    await _pump(tester, lang: 'ar', fontScale: 2, route: AppRoutes.home);
    expect(tester.takeException(), isNull);
  });

  testWidgets('اللوحي: المحتوى في العرض الأقصى دون أخطاء', (tester) async {
    await _pump(tester, tablet: true, lang: 'ar');
    final row = find.byKey(const Key('prayer-row-fajr'));
    expect(tester.getSize(row).width, lessThanOrEqualTo(840));
    expect(tester.takeException(), isNull);
  });
}
