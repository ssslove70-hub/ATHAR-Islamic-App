import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

/// المسار الظاهر فعليًا، بما في ذلك الصفحات المفتوحة بـ push.
String _location(ProviderContainer c) {
  final config = c.read(appRouterProvider).routerDelegate.currentConfiguration;
  final last = config.last;
  return last is ImperativeRouteMatch ? last.matches.uri.path : config.uri.path;
}

Future<ProviderContainer> _pumpHome(WidgetTester tester) async {
  final c = makeContainer();
  await tester.pumpWidget(appFor(c));
  await tester.pumpAndSettle();
  return c;
}

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  group('الوصول السريع في الرئيسية', () {
    const cases = {
      'qa-mushaf': AppRoutes.quran,
      'qa-hifz': AppRoutes.memorization,
      'qa-adhkar': AppRoutes.adhkar,
      'qa-qibla': AppRoutes.qibla,
      'qa-prayer': AppRoutes.prayer,
      'qa-sciences': AppRoutes.sciences,
      'qa-assistant': AppRoutes.assistant,
    };
    for (final MapEntry(key: key, value: route) in cases.entries) {
      testWidgets('$key ← $route', (tester) async {
        usePhoneSize(tester);
        final c = await _pumpHome(tester);
        await _tapVisible(tester, find.byKey(Key(key)));
        expect(_location(c), route);
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('بطاقة الساعة تفتح التقويم، وبطاقة الصلاة تفتح الصلاة', (tester) async {
    usePhoneSize(tester);
    final c = await _pumpHome(tester);
    await tester.tap(find.byKey(const Key('clock-card')));
    await tester.pumpAndSettle();
    expect(_location(c), AppRoutes.calendar);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('prayer-card')));
    expect(_location(c), AppRoutes.prayer);
  });

  group('قائمة «المزيد»', () {
    const cases = {
      'more-prayer': AppRoutes.prayer,
      'more-adhkar': AppRoutes.adhkar,
      'more-qibla': AppRoutes.qibla,
      'more-compass': AppRoutes.compass,
      'more-calendar': AppRoutes.calendar,
      'more-journeys': AppRoutes.journeys,
      'more-library': AppRoutes.myLibrary,
      'more-settings': AppRoutes.settings,
      'more-about': AppRoutes.about,
    };
    for (final MapEntry(key: key, value: route) in cases.entries) {
      testWidgets('$key ← $route', (tester) async {
        usePhoneSize(tester);
        final c = await _pumpHome(tester);
        await tester.tap(find.byKey(const Key('open-more')));
        await tester.pumpAndSettle();
        expect(_location(c), AppRoutes.more);
        await _tapVisible(tester, find.byKey(Key(key)));
        expect(_location(c), route);
      });
    }
  });

  testWidgets('على اللوحي: زر المزيد في NavigationRail ولا يظهر زر الهاتف', (tester) async {
    useTabletSize(tester);
    final c = await _pumpHome(tester);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byKey(const Key('open-more')), findsNothing);
    await tester.tap(find.byKey(const Key('rail-more')));
    await tester.pumpAndSettle();
    expect(_location(c), AppRoutes.more);
  });

  testWidgets('على الهاتف: شريط سفلي ولا NavigationRail', (tester) async {
    usePhoneSize(tester);
    await _pumpHome(tester);
    expect(find.byKey(const Key('bottom-nav')), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
  });

  testWidgets('أدوات التحفيظ وأقسام العلوم والأذكار تفتح صفحاتها الداخلية', (tester) async {
    usePhoneSize(tester);
    final c = await _pumpHome(tester);
    final router = c.read(appRouterProvider);

    router.go(AppRoutes.memorization);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('hifz-tool-review')));
    expect(_location(c), AppRoutes.memorizationTool('review'));

    router.go(AppRoutes.sciences);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('science-hadith')));
    expect(_location(c), AppRoutes.scienceSection('hadith'));

    router.go(AppRoutes.adhkar);
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.byKey(const Key('adhkar-morning')));
    expect(_location(c), AppRoutes.adhkarCategory('morning'));
  });

  testWidgets('التبويب يحتفظ بحالته عند التنقل بين التبويبات', (tester) async {
    usePhoneSize(tester);
    final c = await _pumpHome(tester);
    final router = c.read(appRouterProvider);
    router.go(AppRoutes.memorizationTool('plan'));
    await tester.pumpAndSettle();
    router.go(AppRoutes.home);
    await tester.pumpAndSettle();
    // العودة إلى تبويب التحفيظ عبر الشريط تُرجع الصفحة الداخلية نفسها.
    final shell = tester.state<StatefulNavigationShellState>(
      find.byType(StatefulNavigationShell),
    );
    shell.widget.goBranch(2);
    await tester.pumpAndSettle();
    expect(_location(c), AppRoutes.memorizationTool('plan'));
  });
}
