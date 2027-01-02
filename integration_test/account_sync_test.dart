import 'package:athar/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/core/cloud/fake_supabase.dart';
import 'helpers/fiqh_ui.dart';
import 'helpers/harness.dart';

/// ضيف ← حساب على خادم اختبار محلي (داخل عملية التطبيق، على 127.0.0.1)، ثم
/// تغييرات دون اتصال ومزامنة عند عودته، ورفض من الخادم لا يمحو الأصل المحلي.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('guest to account, offline edits, reconnect, rejection kept', (
    tester,
  ) async {
    final server = FakeSupabase();
    await server.start();
    addTearDown(server.stop);
    final app = AppHarness(tester, cloudUrl: server.url);
    await app.start();
    final db = app.database;
    Map<String, Map<String, dynamic>> remote() =>
        server.tables['fiqh_issues'] ?? const {};

    // ضيف: بيانات قبل أي حساب.
    await app.addSourceUi('مصدر اختبار');
    final first = await app.addIssueUi('مسألة اختبار 1');
    expect(server.requests, 0);

    // إنشاء حساب من شاشة الحساب، ثم المزامنة من الزر نفسه.
    await app.go(AppRoutes.account);
    await app.enter('account-email', 'device@example.test');
    await app.enter('account-password', 'password-123');
    await app.tap(AppHarness.k('account-sign-up'));
    await app.until(AppHarness.k('account-sync-now'));
    await app.tap(AppHarness.k('account-sync-now'));
    await app.untilTrue(
      () async => remote().containsKey(first),
      what: 'guest issue on the server',
    );

    // انقطاع: تغيير جديد يبقى في الطابور.
    await server.stop();
    final second = await app.addIssueUi('مسألة اختبار 2');
    await app.go(AppRoutes.account);
    await app.tap(AppHarness.k('account-sync-now'));
    await app.frames(20);
    final queued = await db.select(db.syncOutbox).get();
    expect(queued.map((o) => o.rowId), contains(second));
    expect(remote().containsKey(second), isFalse);

    // عودة الاتصال: يصل التغيير مرة واحدة، ولا يتكرر الأول.
    await server.start();
    await app.tap(AppHarness.k('account-sync-now'));
    await app.untilTrue(
      () async => remote().containsKey(second),
      what: 'offline issue on the server',
    );
    expect(remote().keys.toSet(), {first, second});
    await app.untilTrue(
      () async => (await db.select(db.syncOutbox).get()).isEmpty,
      what: 'empty outbox',
    );

    // رفض نهائي من الخادم: السجل المحلي باقٍ، وقيده في الطابور بسبب الرفض.
    server.rejectTables.add('fiqh_issues');
    final refused = await app.addIssueUi('مسألة اختبار 3');
    await app.go(AppRoutes.account);
    await app.tap(AppHarness.k('account-sync-now'));
    await app.untilTrue(() async {
      final o = await db.select(db.syncOutbox).get();
      return o.any((e) => e.rowId == refused && e.lastError != null);
    }, what: 'rejection recorded');
    expect(remote().containsKey(refused), isFalse);
    final local = await db.select(db.fiqhIssues).get();
    expect(local.map((i) => i.id).toSet(), {first, second, refused});
    app.expectHealthy();
  });
}
