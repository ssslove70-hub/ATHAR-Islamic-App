import 'package:athar/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/harness.dart';

/// تشغيل نظيف ثم التنقل بين الأقسام الأساسية عبر واجهة التطبيق نفسه.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('clean start passes the splash and opens the core sections', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.start();
    // شاشة البداية تُزال بعد انتقالها إلى الرئيسية.
    await app.untilGone(AppHarness.k('splash-screen'));
    app.expectHealthy();

    // العلوم ← موسوعة المسائل (بالضغط على البطاقات الحقيقية).
    await app.tap(AppHarness.k('qa-sciences'));
    await app.tap(AppHarness.k('science-fiqh'));
    await app.tap(AppHarness.k('science-fiqh-encyclopedia'));
    await app.until(AppHarness.k('fiqh-add-menu'));
    app.expectHealthy();

    // العلوم ← شجرة الأسانيد.
    await app.go(AppRoutes.sciences);
    await app.tap(AppHarness.k('science-hadith'));
    await app.tap(AppHarness.k('science-isnad-tree'));
    await app.until(AppHarness.k('isnad-add-menu'));
    app.expectHealthy();

    // المكتبة المركزية.
    await app.go(AppRoutes.library);
    await app.until(AppHarness.k('library-list'));
    app.expectHealthy();

    // الحساب: بناء بلا خادم يشرح الوضع المحلي ولا يعرض نموذج الدخول.
    await app.go(AppRoutes.account);
    await app.until(AppHarness.k('account-local-only'));
    expect(AppHarness.k('account-email'), findsNothing);
    app.expectHealthy();

    // العودة إلى الرئيسية.
    await app.go(AppRoutes.home);
    await app.until(AppHarness.k('qa-sciences'));
    app.expectHealthy();
  });
}
