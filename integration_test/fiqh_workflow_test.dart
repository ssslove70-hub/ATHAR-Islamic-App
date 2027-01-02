import 'package:athar/core/data/data_providers.dart';
import 'package:athar/features/fiqh/presentation/fiqh_providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/core/cloud/fake_supabase.dart';
import 'helpers/account_ui.dart';
import 'helpers/fiqh_ui.dart';
import 'helpers/harness.dart';

/// ما بعد الإنشاء في الموسوعة: مقارنة قولين، والمفضلة بعد إعادة التشغيل،
/// والإرسال للمراجعة دون اتصال ثم وصوله مع مصدره عند عودة الاتصال.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('compare, favorite across restart, submit offline with source', (
    tester,
  ) async {
    final server = FakeSupabase();
    await server.start();
    addTearDown(server.stop);
    final app = AppHarness(tester, cloudUrl: server.url);
    await app.start();
    await app.signUpUi('fiqh@example.test');

    await app.addSourceUi('مصدر اختبار');
    final issue = await app.addIssueUi('مسألة اختبار للمقارنة');
    await app.addPositionUi(
      issue,
      text: 'قول اختبار أ',
      quoted: 'نص منقول أ',
      source: 'مصدر اختبار',
    );
    await app.addPositionUi(
      issue,
      text: 'قول اختبار ب',
      quoted: 'نص منقول ب',
      source: 'مصدر اختبار',
      school: 'المالكية',
    );

    // المقارنة تعرض القولين في أعمدة.
    await app.openIssue(issue);
    await app.tap(AppHarness.k('fiqh-compare'));
    await app.until(AppHarness.k('fiqh-compare-columns'));
    expect(find.textContaining('قول اختبار أ'), findsWidgets);
    expect(find.textContaining('قول اختبار ب'), findsWidgets);
    app.expectHealthy();

    // المفضلة تبقى بعد إعادة التشغيل.
    await app.openIssue(issue);
    await app.tap(AppHarness.k('fiqh-favorite'));
    Future<bool> favorite() async =>
        (await app.container.read(favoritesRepositoryProvider.future))
            .contains(fiqhIssueRef(issue));
    await app.untilTrue(favorite, what: 'favorite saved');
    await app.restart();
    expect(await favorite(), isTrue);
    await app.openIssue(issue);
    await app.until(
      find.descendant(
        of: AppHarness.k('fiqh-favorite'),
        matching: find.byIcon(Icons.star_rounded),
      ),
    );

    // إرسال للمراجعة دون اتصال: يُحفظ محليًا ويُنتظر.
    await server.stop();
    await app.tap(AppHarness.k('fiqh-submit'));
    final db = app.database;
    await app.untilTrue(
      () async =>
          (await db.select(db.fiqhIssues).getSingle()).status == 'in_review',
      what: 'local in_review',
    );
    expect(await db.select(db.syncOutbox).get(), isNotEmpty);

    // عودة الاتصال: المسألة وأقوالها ومصدرها على الخادم قيد المراجعة.
    await server.start();
    await app.syncNowUi();
    String? remote(String table, String id) =>
        server.tables[table]?[id]?['status'] as String?;
    final src = (await db.select(db.scholarlySources).getSingle()).id;
    final positions = await db.select(db.fiqhPositions).get();
    await app.untilTrue(
      () async =>
          remote('fiqh_issues', issue) == 'in_review' &&
          positions.every(
            (p) => remote('fiqh_positions', p.id) == 'in_review',
          ) &&
          remote('scholarly_sources', src) == 'in_review',
      what: 'issue, positions and source in review on the server',
    );
    app.expectHealthy();
  });
}
