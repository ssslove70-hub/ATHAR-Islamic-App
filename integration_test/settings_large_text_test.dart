import 'package:athar/core/router/app_routes.dart';
import 'package:athar/features/settings/domain/app_settings.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fiqh_ui.dart';
import 'helpers/harness.dart';

/// الإعدادات من عناصرها نفسها: الإنجليزية وأكبر خط، ثم جولة في الشاشات
/// الأساسية ببيانات فيها، دون Overflow أو استثناء.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('English at the largest text size across core screens', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.start();
    await app.addSourceUi('مصدر اختبار');
    final issue = await app.addIssueUi('مسألة اختبار بخط كبير');

    await app.go(AppRoutes.settings);
    await app.tap(
      find.descendant(
        of: AppHarness.k('language-selector'),
        matching: find.text('English'),
      ),
    );
    await app.untilTrue(
      () async => app.container.read(settingsProvider).languageCode == 'en',
      what: 'English selected',
    );
    // أقصى اليمين في الاتجاه LTR هو أكبر خط.
    final slider = AppHarness.k('font-scale');
    await app.reveal(slider);
    await tester.tapAt(tester.getTopRight(slider) + const Offset(-4, 24));
    await app.untilTrue(
      () async =>
          app.container.read(settingsProvider).fontScale ==
          AppSettings.maxFontScale,
      what: 'largest font scale',
    );
    expect(Localizations.localeOf(tester.element(slider)).languageCode, 'en');

    for (final route in [
      AppRoutes.home,
      AppRoutes.sciences,
      AppRoutes.fiqh,
      AppRoutes.fiqhIssue(issue),
      AppRoutes.library,
      AppRoutes.isnad,
      AppRoutes.quran,
      AppRoutes.account,
    ]) {
      await app.go(route);
      await app.frames(16);
      app.expectHealthy();
    }
  });
}
