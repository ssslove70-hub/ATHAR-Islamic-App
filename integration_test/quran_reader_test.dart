import 'package:athar/core/router/app_routes.dart';
import 'package:athar/features/quran/domain/quran_models.dart';
import 'package:athar/features/quran/presentation/quran_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/harness.dart';

/// المصحف من واجهته: الفهرس ← السورة ← التالي والسابق واختيار آية، وبطاقة
/// المتابعة. لا خط قرآني معتمد مضمّن بعد (المرحلة 4)، فلا يُعرض النص القرآني
/// بخط غير معتمد: تظهر بطاقة الانتظار بدل النص، ويُختبر ذلك صراحة.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('index to reader, navigator, picker, continue card', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.start();
    AyahRef? at() => app.container.read(quranSessionPositionProvider);

    await app.go(AppRoutes.quran);
    await app.reveal(AppHarness.k('quran-surah-index'));
    // جلسة جديدة: لا موضع قراءة.
    expect(AppHarness.k('quran-continue'), findsNothing);
    expect(at(), isNull);

    await app.tap(AppHarness.k('surah-1'));
    await app.until(AppHarness.k('ayah-navigator'));
    // بلا خط معتمد: بطاقة الانتظار، ولا نص قرآني بخط بديل.
    await app.until(AppHarness.k('ayah-text-awaits-font'));
    expect(AppHarness.k('ayah-text'), findsNothing);
    expect(at(), const AyahRef(1, 1));
    app.expectHealthy();

    await app.tap(AppHarness.k('ayah-next'));
    await app.untilTrue(() async => at() == const AyahRef(1, 2), what: 'next');
    await app.tap(AppHarness.k('ayah-prev'));
    await app.untilTrue(() async => at() == const AyahRef(1, 1), what: 'prev');

    await app.tap(AppHarness.k('ayah-choose'));
    await app.tap(AppHarness.k('pick-ayah-5'));
    await app.untilTrue(
      () async => at() == const AyahRef(1, 5),
      what: 'pick 5',
    );
    app.expectHealthy();

    // الفهرس يعرض بطاقة المتابعة، وتفتح الموضع نفسه.
    await app.go(AppRoutes.quran);
    await app.reveal(AppHarness.k('quran-continue'));
    await app.tap(AppHarness.k('quran-continue'));
    await app.until(AppHarness.k('ayah-navigator'));
    expect(at(), const AyahRef(1, 5));
    app.expectHealthy();

    // الموضع للجلسة فقط: لا يبقى بعد إعادة التشغيل.
    await app.restart();
    await app.go(AppRoutes.quran);
    await app.reveal(AppHarness.k('quran-surah-index'));
    expect(AppHarness.k('quran-continue'), findsNothing);
    app.expectHealthy();
  });
}
