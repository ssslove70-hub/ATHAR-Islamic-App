@Tags(['golden'])
library;

import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/prayer/presentation/prayer_persistence.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

typedef _Config = ({
  String name,
  Size logical,
  double dpr,
  String lang,
  ThemeMode mode,
});

const _configs = <_Config>[
  (
    name: 'phone_ar_light',
    logical: Size(360, 780),
    dpr: 2,
    lang: 'ar',
    mode: ThemeMode.light,
  ),
  (
    name: 'phone_ar_dark',
    logical: Size(360, 780),
    dpr: 2,
    lang: 'ar',
    mode: ThemeMode.dark,
  ),
  (
    name: 'phone_en_light',
    logical: Size(360, 780),
    dpr: 2,
    lang: 'en',
    mode: ThemeMode.light,
  ),
  (
    name: 'tablet_ar_dark',
    logical: Size(1280, 800),
    dpr: 1,
    lang: 'ar',
    mode: ThemeMode.dark,
  ),
];

/// الحالة الجاهزة بموقع ثابت للاختبار فقط (مكة، أم القرى، Asia/Riyadh)،
/// عند fixedNow (2024-03-11 12:00 بتوقيت الرياض).
const _screens = <String, String>{
  'prayer_ready': AppRoutes.prayer,
  'home_prayer_ready': AppRoutes.home,
  'prayer_settings': AppRoutes.prayerSettings,
  'qibla_ready': AppRoutes.qibla,
};

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  for (final MapEntry(key: screen, value: route) in _screens.entries) {
    group(screen, () {
      for (final config in _configs) {
        testWidgets(config.name, (tester) async {
          tester.view.physicalSize = config.logical * config.dpr;
          tester.view.devicePixelRatio = config.dpr;
          addTearDown(tester.view.reset);

          // مخزن فوري: الصور تُظهر حالة الحفظ الفعلية «محفوظ».
          final c = makeContainer(
            overrides: [
              prayerSettingsStoreProvider.overrideWithValue(
                InstantPrayerStore(),
              ),
            ],
          );
          final ctrl = c.read(settingsProvider.notifier)
            ..setLanguage(config.lang)
            ..setThemeMode(config.mode);
          if (screen == 'qibla_ready') {
            // لندن للاختبار فقط: موقع بعيد يُظهر خط الاتجاه بوضوح.
            ctrl.setPrayerLocation(
              latitude: 51.5074,
              longitude: -0.1278,
              timeZoneId: 'Europe/London',
              label: config.lang == 'ar' ? 'لندن' : 'London',
            );
          } else if (screen != 'prayer_settings') {
            ctrl
              ..setPrayerMethod('umm_al_qura')
              ..setPrayerLocation(
                latitude: 21.427009,
                longitude: 39.828685,
                timeZoneId: 'Asia/Riyadh',
                label: config.lang == 'ar' ? 'مكة المكرمة' : 'Makkah',
              );
          }
          await tester.pumpWidget(appFor(c));
          await tester.pumpAndSettle();
          c.read(appRouterProvider).go(route);
          await tester.pumpAndSettle();

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/${screen}_${config.name}.png'),
          );
        });
      }
    });
  }
}
