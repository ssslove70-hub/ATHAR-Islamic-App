import 'package:athar/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/harness.dart';

/// قسم الأسانيد من واجهته، دون إنشاء حديث أو متن (لا نص شرعي مختلق):
/// حالة البداية الفارغة، وإضافة مصدر وراوٍ بتسمية اختبار محايدة، وبقاؤهما بعد
/// إعادة التشغيل، والبحث بالراوي وبالمصدر، وحالة «لا نتائج».
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('empty state, add source and narrator, restart, search', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.start();

    Future<void> openIsnad() async {
      await app.go(AppRoutes.isnad);
      await app.until(AppHarness.k('isnad-add-menu'));
    }

    Future<void> add(String item, String field, String value) async {
      await openIsnad();
      await app.tap(AppHarness.k('isnad-add-menu'));
      await app.tap(find.text(item).last);
      await app.enter(field, value);
      await app.tap(AppHarness.k('isnad-save'));
      await app.untilGone(AppHarness.k('isnad-save'));
    }

    Future<void> search(String mode, String q) async {
      await openIsnad();
      await app.tap(find.text(mode).last);
      await app.enter('isnad-search', q);
      await app.frames();
    }

    await openIsnad();
    await app.until(find.text('لا أحاديث بعد'));
    app.expectHealthy();

    await add('إضافة مصدر', 'isnad-source-title', 'مصدر اختبار للأسانيد');
    await add('إضافة راوٍ', 'isnad-narrator-name', 'راو اختبار');

    await app.restart();
    final db = app.db!;
    expect((await db.select(db.narrators).get()).single.name, 'راو اختبار');
    expect(
      (await db.select(db.scholarlySources).get()).single.title,
      'مصدر اختبار للأسانيد',
    );

    await search('الراوي', 'راو اختبار');
    await app.until(find.text('راو اختبار'));
    await search('المصدر', 'للأسانيد');
    await app.until(find.textContaining('مصدر اختبار للأسانيد'));
    await search('الراوي', 'zzqx-لا-نتيجة');
    await app.until(find.text('لا نتائج'));
    app.expectHealthy();
  });
}
