import 'package:athar/core/data/data_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/core/cloud/fake_supabase.dart';
import 'helpers/account_ui.dart';
import 'helpers/fiqh_ui.dart';
import 'helpers/harness.dart';

/// جهاز واحد وحساب واحد: الخروج يعيد الضيف فلا يرى مسودات الحساب، والدخول
/// مجددًا يعيدها كما هي، دون تكرار على الجهاز أو الخادم.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('sign out hides account drafts, sign in brings them back', (
    tester,
  ) async {
    final server = FakeSupabase();
    await server.start();
    addTearDown(server.stop);
    final app = AppHarness(tester, cloudUrl: server.url);
    await app.start();
    final guest = await app.container.read(currentOwnerIdProvider.future);

    final owner = await app.signUpUi('switch@example.test');
    expect(owner, isNot(guest));
    await app.addSourceUi('مصدر اختبار');
    final issue = await app.addIssueUi('مسألة اختبار للحساب');
    await app.syncNowUi();
    await app.untilTrue(
      () async => server.tables['fiqh_issues']?.containsKey(issue) ?? false,
      what: 'issue on the server',
    );

    // الخروج: الضيف لا يرى مسودة الحساب في قائمة الموسوعة.
    await app.signOutUi();
    expect(await app.container.read(currentOwnerIdProvider.future), guest);
    await app.openFiqh();
    await app.frames(20);
    expect(AppHarness.k('fiqh-issue-$issue'), findsNothing);
    expect(find.text('مسألة اختبار للحساب'), findsNothing);
    app.expectHealthy();

    // الدخول مجددًا: تعود المسودة، وتبقى نسخة واحدة هنا وعلى الخادم.
    expect(await app.signInUi('switch@example.test'), owner);
    await app.syncNowUi();
    await app.openFiqh();
    await app.reveal(AppHarness.k('fiqh-issue-$issue'));
    final db = app.database;
    final rows = await (db.select(
      db.fiqhIssues,
    )..where((t) => t.id.equals(issue))).get();
    expect(rows, hasLength(1));
    expect(rows.single.ownerId, owner);
    expect(server.tables['fiqh_issues']!.keys.where((k) => k == issue), [
      issue,
    ]);
    app.expectHealthy();
  });
}
