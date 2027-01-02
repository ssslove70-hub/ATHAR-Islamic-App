import 'package:athar/core/router/app_routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'helpers/fiqh_ui.dart';
import 'helpers/harness.dart';

/// ضيف بلا خادم: مصدر ومسألة وقول ودليل من نماذج التطبيق، ثم إعادة تشغيل.
/// يبقى كل شيء، بعلاقاته، ويفتح الدليل آيته في المصحف.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('records made in the UI survive a restart, links intact', (
    tester,
  ) async {
    final app = AppHarness(tester);
    await app.start();

    await app.addSourceUi('مصدر اختبار');
    final issue = await app.addIssueUi('مسألة اختبار');
    await app.addPositionUi(
      issue,
      text: 'قول اختبار',
      quoted: 'نص منقول اختبار',
      source: 'مصدر اختبار',
    );
    final verse = await app.addAyahEvidenceUi(
      issue,
      ayahKey: '1:1',
      source: 'مصدر اختبار',
    );
    app.expectHealthy();

    await app.restart();

    // القاعدة بعد إعادة الفتح: السجلات وعلاقاتها.
    final db = app.database;
    final src = (await db.select(db.scholarlySources).get()).single;
    final pos = (await db.select(db.fiqhPositions).get()).single;
    final ev = (await db.select(db.fiqhEvidences).get()).single;
    expect(pos.issueId, issue);
    expect(pos.sourceId, src.id);
    expect(ev.issueId, issue);
    expect(ev.sourceId, src.id);
    expect(ev.ayahKey, '1:1');
    expect(ev.evidenceText, verse);

    // الواجهة بعد إعادة التشغيل.
    await app.openIssue(issue);
    await app.until(find.text('مسألة اختبار'));
    await app.until(AppHarness.k('fiqh-position-${pos.id}'));
    expect(find.textContaining('نص منقول اختبار'), findsWidgets);
    await app.until(AppHarness.k('fiqh-evidence-${ev.id}'));
    app.expectHealthy();

    // رابط الآية يفتح المصحف على السورة.
    await app.tap(AppHarness.k('fiqh-open-ayah-${ev.id}'));
    await app.frames(20);
    expect(app.location, startsWith(AppRoutes.quranSurah(1).split('?').first));
    app.expectHealthy();
  });
}
