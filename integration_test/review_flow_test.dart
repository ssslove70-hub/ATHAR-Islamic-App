import 'package:athar/core/data/data_providers.dart';
import 'package:athar/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/core/cloud/fake_supabase.dart';
import 'helpers/harness.dart';

const _issue = '7a000000-0000-4000-8000-0000000000a1';
const _author = '00000000-0000-4000-8000-00000000a001';

/// المراجعة من واجهة التطبيق على ثلاثة أجهزة متتالية: مراجع بلا أزرار قرار،
/// ومعتمد يقرر بعد التأكيد ويرى القرار في السجل، وقارئ يستلم المعتمد.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('reviewer sees, approver decides, reader receives', (
    tester,
  ) async {
    final server = FakeSupabase();
    await server.start();
    addTearDown(server.stop);
    final stamp = DateTime.utc(2030).toIso8601String();
    server.seed('fiqh_issues', {
      'id': _issue,
      'owner_id': _author,
      'status': 'in_review',
      'title': 'مسألة اختبار للمراجعة',
      'chapter': 'taharah',
      'created_at': stamp,
      'updated_at': stamp,
      'deleted_at': null,
      'version': 1,
      'search_text': 'مسالة اختبار للمراجعة',
    });

    /// جهاز جديد: إنشاء حساب من شاشة الحساب، ثم منح الدور (كما يفعل المشرف
    /// على الخادم) وإعادة تشغيل التطبيق ليقرأ الأدوار.
    Future<AppHarness> device(String email, String? role) async {
      final app = AppHarness(tester, cloudUrl: server.url);
      await app.start();
      await app.go(AppRoutes.account);
      await app.enter('account-email', email);
      await app.enter('account-password', 'password-123');
      await app.tap(AppHarness.k('account-sign-up'));
      await app.until(AppHarness.k('account-sync-now'));
      final uid = await app.container.read(currentOwnerIdProvider.future);
      if (role != null) server.roles[uid] = {role};
      await app.restart();
      return app;
    }

    Future<void> openReview(AppHarness app) async {
      await app.go(AppRoutes.account);
      await app.tap(AppHarness.k('account-review'));
      await app.until(AppHarness.k('review-item-$_issue'));
    }

    // المراجع: يرى القائمة، ولا أزرار اعتماد أو رد.
    final reviewer = await device('reviewer@example.test', 'sharia_reviewer');
    await openReview(reviewer);
    expect(AppHarness.k('review-approve-$_issue'), findsNothing);
    expect(AppHarness.k('review-reject-$_issue'), findsNothing);
    reviewer.expectHealthy();

    // المعتمد: يعتمد بعد التأكيد، فيخرج السجل من القائمة ويظهر القرار.
    final approver = await device('approver@example.test', 'sharia_approver');
    await openReview(approver);
    await approver.tap(AppHarness.k('review-approve-$_issue'));
    await approver.tap(AppHarness.k('review-confirm'));
    await approver.untilTrue(
      () async =>
          server.tables['fiqh_issues']![_issue]!['status'] == 'approved',
      what: 'approved on the server',
    );
    await approver.untilGone(AppHarness.k('review-item-$_issue'));
    await approver.tap(AppHarness.k('review-tab-log'));
    await approver.until(AppHarness.k('review-log-rev-1'));
    approver.expectHealthy();

    // القارئ: حساب عادي يزامن فيستلم المعتمد ويفتحه دون أزرار مراجعة.
    final reader = await device('reader@example.test', null);
    await reader.go(AppRoutes.account);
    expect(AppHarness.k('account-review'), findsNothing);
    await reader.tap(AppHarness.k('account-sync-now'));
    final db = reader.db!;
    await reader.untilTrue(
      () async => (await db.select(db.fiqhIssues).get()).any(
        (i) => i.id == _issue && i.status == 'approved',
      ),
      what: 'approved issue on the reader device',
    );
    await reader.go(AppRoutes.fiqhIssue(_issue));
    await reader.until(find.text('مسألة اختبار للمراجعة'));
    reader.expectHealthy();
  });
}
