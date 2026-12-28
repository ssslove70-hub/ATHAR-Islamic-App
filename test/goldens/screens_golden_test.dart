@Tags(['golden'])
library;

import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// حالة عرض: المقاس والكثافة واللغة والمظهر.
typedef _Config = ({String name, Size logical, double dpr, String lang, ThemeMode mode});

const _configs = <_Config>[
  (name: 'phone_ar_light', logical: Size(360, 780), dpr: 2, lang: 'ar', mode: ThemeMode.light),
  (name: 'phone_ar_dark', logical: Size(360, 780), dpr: 2, lang: 'ar', mode: ThemeMode.dark),
  (name: 'phone_en_light', logical: Size(360, 780), dpr: 2, lang: 'en', mode: ThemeMode.light),
  (name: 'tablet_ar_dark', logical: Size(1280, 800), dpr: 1, lang: 'ar', mode: ThemeMode.dark),
];

const _screens = <String, String>{
  'home': AppRoutes.home,
  'quran': AppRoutes.quran,
  'memorization': AppRoutes.memorization,
  'sciences': AppRoutes.sciences,
  'research_search': AppRoutes.researchSearch,
  'assistant': AppRoutes.assistant,
  'calendar': AppRoutes.calendar,
  // قبل الإعداد: حالة فارغة بلا أوقات. الحالة الجاهزة في prayer_golden_test.
  'prayer': AppRoutes.prayer,
  // بلا موقع: لا خط ولا زاوية. الحالة الجاهزة في prayer_golden_test.
  'qibla': AppRoutes.qibla,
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

          final c = makeContainer();
          c.read(settingsProvider.notifier)
            ..setLanguage(config.lang)
            ..setThemeMode(config.mode);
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
