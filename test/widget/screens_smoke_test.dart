import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/adhkar/domain/adhkar_category.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/memorization/domain/memorization_tool.dart';
import 'package:athar/features/sciences/domain/science_section.dart';
import 'package:athar/features/settings/domain/app_settings.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// كل مسارات المرحلة الثانية.
final _routes = <String>[
  AppRoutes.splash,
  AppRoutes.home,
  AppRoutes.quran,
  AppRoutes.memorization,
  for (final t in MemorizationTool.values) AppRoutes.memorizationTool(t.id),
  AppRoutes.sciences,
  for (final s in ScienceSection.values) AppRoutes.scienceSection(s.id),
  AppRoutes.assistant,
  AppRoutes.settings,
  AppRoutes.more,
  AppRoutes.prayer,
  AppRoutes.adhkar,
  for (final c in AdhkarCategory.values) AppRoutes.adhkarCategory(c.id),
  AppRoutes.qibla,
  AppRoutes.compass,
  AppRoutes.calendar,
  AppRoutes.myLibrary,
  AppRoutes.journeys,
  AppRoutes.about,
  AppRoutes.privacy,
];

/// يزور كل المسارات ويتحقق من عدم وجود استثناءات أو تجاوز للحدود (overflow).
/// أي تجاوز في Flutter يُبلَّغ كخطأ فيُفشل الاختبار تلقائيًا.
Future<void> _visitAll(
  WidgetTester tester,
  ProviderContainer container, {
  required TextDirection expectedDirection,
}) async {
  await tester.pumpWidget(appFor(container));
  await tester.pumpAndSettle();
  final router = container.read(appRouterProvider);
  for (final route in _routes) {
    router.go(route);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: route);
    final scaffold = find.byType(Scaffold).last;
    expect(scaffold, findsOneWidget, reason: route);
    expect(Directionality.of(tester.element(scaffold)), expectedDirection,
        reason: route);
  }
}

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  testWidgets('كل الشاشات: عربي، فاتح، هاتف', (tester) async {
    usePhoneSize(tester);
    final c = makeContainer();
    c.read(settingsProvider.notifier).setThemeMode(ThemeMode.light);
    await _visitAll(tester, c, expectedDirection: TextDirection.rtl);
  });

  testWidgets('كل الشاشات: إنجليزي (LTR)، داكن، هاتف', (tester) async {
    usePhoneSize(tester);
    final c = makeContainer();
    c.read(settingsProvider.notifier)
      ..setLanguage('en')
      ..setThemeMode(ThemeMode.dark);
    await _visitAll(tester, c, expectedDirection: TextDirection.ltr);
  });

  testWidgets('كل الشاشات: عربي، داكن، جهاز لوحي', (tester) async {
    useTabletSize(tester);
    final c = makeContainer();
    c.read(settingsProvider.notifier).setThemeMode(ThemeMode.dark);
    await _visitAll(tester, c, expectedDirection: TextDirection.rtl);
  });

  testWidgets('كل الشاشات: تكبير الخط ×2 على هاتف', (tester) async {
    usePhoneSize(tester);
    final c = makeContainer();
    c.read(settingsProvider.notifier).setFontScale(AppSettings.maxFontScale);
    await _visitAll(tester, c, expectedDirection: TextDirection.rtl);
  });

  testWidgets('كل الشاشات: إنجليزي، تكبير الخط ×2، جهاز لوحي', (tester) async {
    useTabletSize(tester);
    final c = makeContainer();
    c.read(settingsProvider.notifier)
      ..setLanguage('en')
      ..setFontScale(AppSettings.maxFontScale);
    await _visitAll(tester, c, expectedDirection: TextDirection.ltr);
  });
}
