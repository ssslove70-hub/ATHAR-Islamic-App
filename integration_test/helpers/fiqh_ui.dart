import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:athar/core/router/app_routes.dart';
import 'package:athar/features/quran/domain/quran_models.dart';
import 'package:athar/features/quran/presentation/quran_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness.dart';

/// خطوات موسوعة المسائل عبر نماذج التطبيق نفسها. النصوص تسميات اختبار محايدة؛
/// نص الآية يُقرأ حرفيًا من مصحف Tanzil المضمّن في التطبيق، لا يُكتب باليد.
extension FiqhUi on AppHarness {
  AtharDatabase get database => container.read(atharDatabaseProvider);

  Future<void> openFiqh() async {
    await go(AppRoutes.fiqh);
    await until(AppHarness.k('fiqh-add-menu'));
  }

  Future<void> addSourceUi(String title) async {
    await openFiqh();
    await tap(AppHarness.k('fiqh-add-menu'));
    await tap(find.text('إضافة مصدر').last);
    await enter('isnad-source-title', title);
    await tap(AppHarness.k('isnad-save'));
    await untilGone(AppHarness.k('isnad-save'));
  }

  /// ينشئ المسألة ويعيد معرّفها كما حفظته القاعدة.
  Future<String> addIssueUi(String title) async {
    await openFiqh();
    await tap(AppHarness.k('fiqh-add-menu'));
    await tap(AppHarness.k('fiqh-new-issue'));
    await enter('fiqh-issue-title', title);
    await tap(AppHarness.k('isnad-save'));
    await untilGone(AppHarness.k('isnad-save'));
    final rows = await (database.select(
      database.fiqhIssues,
    )..where((t) => t.title.equals(title))).get();
    return rows.single.id;
  }

  Future<void> openIssue(String id) async {
    await go(AppRoutes.fiqhIssue(id));
    await until(AppHarness.k('fiqh-add-position'));
  }

  Future<void> addPositionUi(
    String issueId, {
    required String text,
    required String quoted,
    required String source,
    String? school,
  }) async {
    await openIssue(issueId);
    await tap(AppHarness.k('fiqh-add-position'));
    if (school != null) await choose('fiqh-position-school', school);
    await enter('fiqh-position-text', text);
    await enter('fiqh-position-quoted', quoted);
    await choose('isnad-source-field', source);
    await tap(AppHarness.k('isnad-save'));
    await untilGone(AppHarness.k('isnad-save'));
  }

  /// دليل من القرآن بمفتاح آية حقيقي، ونصه منسوخ حرفيًا من المصحف المضمّن.
  Future<String> addAyahEvidenceUi(
    String issueId, {
    required String ayahKey,
    required String source,
  }) async {
    final ref = AyahRef.tryParse(ayahKey)!;
    final verse = (await container.read(quranTextProvider.future)).ayah(ref);
    await openIssue(issueId);
    await tap(AppHarness.k('fiqh-add-evidence'));
    await enter('fiqh-evidence-ayah', ayahKey);
    await enter('fiqh-evidence-text', verse.text);
    await choose('isnad-source-field', source);
    await tap(AppHarness.k('isnad-save'));
    await untilGone(AppHarness.k('isnad-save'));
    return verse.text;
  }
}
