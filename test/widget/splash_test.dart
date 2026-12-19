import 'package:athar/core/router/app_router.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:athar/features/splash/presentation/splash_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

String _path(ProviderContainer c) =>
    c.read(appRouterProvider).routerDelegate.currentConfiguration.uri.path;

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  testWidgets('تبدأ بالشاشة الافتتاحية: الشعار والاسم والعبارة (عربي، RTL)', (tester) async {
    usePhoneSize(tester);
    final c = makeContainer();
    await tester.pumpWidget(appFor(c));
    await tester.pump();

    expect(_path(c), AppRoutes.splash);
    expect(find.byKey(const Key('splash-logo')), findsOneWidget);
    expect(find.text('أَثَر'), findsOneWidget);
    expect(find.text('رفيقك في القرآن والعلم والعبادة'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(const Key('splash-title')))),
      TextDirection.rtl,
    );
    expect(find.bySemanticsLabel(RegExp('رفيقك في القرآن')), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('بالإنجليزية (LTR)', (tester) async {
    usePhoneSize(tester);
    final c = makeContainer();
    c.read(settingsProvider.notifier).setLanguage('en');
    await tester.pumpWidget(appFor(c));
    await tester.pump();
    expect(find.text('ATHAR'), findsOneWidget);
    expect(find.text('Your companion in Quran, knowledge and worship'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(const Key('splash-title')))),
      TextDirection.ltr,
    );
    await tester.pumpAndSettle();
  });

  testWidgets('تنتقل إلى الرئيسية بعد مدتها ولا تبقى في سجل الرجوع', (tester) async {
    usePhoneSize(tester);
    final c = makeContainer();
    await tester.pumpWidget(appFor(c));
    await tester.pump();
    await tester.pump(SplashScreen.duration - const Duration(milliseconds: 100));
    expect(find.byKey(const Key('splash-screen')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(_path(c), AppRoutes.home);
    expect(find.byKey(const Key('splash-screen')), findsNothing);
    expect(find.byKey(const Key('clock-card')), findsOneWidget);
    expect(c.read(appRouterProvider).canPop(), isFalse);
  });

  testWidgets('تقليل الحركة يقصّر المدة', (tester) async {
    usePhoneSize(tester);
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final c = makeContainer();
    await tester.pumpWidget(appFor(c));
    await tester.pump();
    // بلا حركة: لا تلاشٍ ولا انزلاق.
    expect(
      find.descendant(
        of: find.byKey(const Key('splash-screen')),
        matching: find.byType(FadeTransition),
      ),
      findsNothing,
    );
    await tester.pump(SplashScreen.reducedDuration + const Duration(milliseconds: 50));
    await tester.pumpAndSettle();
    expect(_path(c), AppRoutes.home);
  });
}
