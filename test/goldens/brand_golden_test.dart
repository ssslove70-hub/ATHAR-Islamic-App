@Tags(['golden'])
library;

import 'package:athar/core/widgets/athar_logo.dart';
import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  for (final (name, lang, mode) in const [
    ('phone_ar_light', 'ar', ThemeMode.light),
    ('phone_ar_dark', 'ar', ThemeMode.dark),
    ('phone_en_light', 'en', ThemeMode.light),
  ]) {
    testWidgets('الشاشة الافتتاحية $name', (tester) async {
      usePhoneSize(tester);
      final c = makeContainer();
      c.read(settingsProvider.notifier)
        ..setLanguage(lang)
        ..setThemeMode(mode);
      await tester.pumpWidget(appFor(c));
      // منتصف العرض: اكتمل الظهور، ومؤشر التقدم عند النصف.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const Key('splash-screen')), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/splash_$name.png'),
      );
      await tester.pumpAndSettle();
    });
  }

  testWidgets('شعار أثر', (tester) async {
    await tester.pumpWidget(const Center(
      child: RepaintBoundary(child: AtharLogo(size: 192)),
    ));
    await expectLater(find.byType(AtharLogo), matchesGoldenFile('goldens/logo_192.png'));
  });
}
