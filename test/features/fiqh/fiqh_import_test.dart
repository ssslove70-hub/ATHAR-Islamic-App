import 'dart:convert';

import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/features/isnad/data/isnad_import.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/isnad/domain/isnad_import_format.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// ملف اختبار محايد؛ لا محتوى فقهي حقيقي.
String file(Map<String, Object?> extra) => jsonEncode({
  'format': importFormat,
  'version': importVersion,
  'sources': [
    {'ref': 's', 'title': 'مصدر اختبار'},
  ],
  'hadiths': [
    {'ref': 'h', 'title': 'حديث اختبار', 'matn': 'متن اختبار'},
  ],
  'fiqhIssues': [
    {'ref': 'i', 'title': 'مسألة اختبار', 'chapter': 'taharah'},
  ],
  ...extra,
});

void main() {
  test('أقسام الموسوعة تُفحص: قائل ومصدر ونوع دليل وآية صحيحة', () {
    final r = checkImport(
      file({
        'fiqhPositions': [
          {
            'ref': 'p',
            'issue': 'i',
            'position': 'قول',
            'quotedText': 'نص',
            'citation': {'source': 's'},
          },
          {
            'ref': 'p2',
            'issue': 'i',
            'school': 'Hanafi',
            'position': 'قول',
            'quotedText': 'نص',
          },
        ],
        'fiqhEvidences': [
          {
            'issue': 'i',
            'kind': 'quran',
            'ayah': '1:8',
            'text': 'د',
            'citation': {'source': 's'},
          },
          {
            'issue': 'i',
            'kind': 'hadith',
            'text': 'د',
            'citation': {'source': 's'},
          },
          {
            'issue': 'nope',
            'kind': 'fatwa',
            'text': 'د',
            'citation': {'source': 's'},
          },
        ],
      }),
    );
    final paths = r.errors.map((e) => e.path).toList();
    expect(r.ok, isFalse);
    expect(
      paths,
      containsAll(<String>[
        'fiqhPositions[0]',
        'fiqhPositions[1].school',
        'fiqhPositions[1].citation',
        'fiqhEvidences[0].ayah',
        'fiqhEvidences[1].hadith',
        'fiqhEvidences[2].kind',
        'fiqhEvidences[2].issue',
      ]),
    );
  });

  test('ملف سليم يُستورد مسودات بمصادرها، ويُسجل الاستيراد', () async {
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = IsnadRepository(db, 'owner-a');
    final report = checkImport(
      file({
        'fiqhPositions': [
          {
            'ref': 'p',
            'issue': 'i',
            'school': 'maliki',
            'position': 'قول',
            'quotedText': 'نص منقول',
            'citation': {'source': 's', 'volume': '1', 'page': '7'},
          },
        ],
        'fiqhEvidences': [
          {
            'issue': 'i',
            'position': 'p',
            'kind': 'hadith',
            'hadith': 'h',
            'text': 'دليل',
            'citation': {'source': 's'},
            'takhrij': {'source': 's', 'page': '2'},
          },
          {
            'issue': 'i',
            'kind': 'quran',
            'ayah': '2:255',
            'text': 'دليل',
            'citation': {'source': 's'},
          },
        ],
      }),
    );
    expect(report.errors, isEmpty);
    await IsnadImporter(repo).apply(report, label: 'test.json');
    final fiqh = FiqhRepository(db, 'owner-a');
    final issue = (await fiqh.issues()).single;
    final v = (await fiqh.issueView(issue.id))!;
    expect(v.positions.single.quotedText, 'نص منقول');
    expect((v.positions.single.volume, v.positions.single.page), ('1', '7'));
    expect(v.evidences, hasLength(2));
    expect([
      issue.status,
      ...v.positions.map((p) => p.status),
    ], everyElement(ScholarlyStatus.draft));
    final imports = await (db.select(
      db.scholarlyRevisions,
    )..where((r) => r.action.equals('import'))).get();
    expect(
      imports.map((r) => r.entity),
      containsAll([
        SyncEntity.fiqhIssues,
        SyncEntity.fiqhPositions,
        SyncEntity.fiqhEvidences,
      ]),
    );
  });
}
