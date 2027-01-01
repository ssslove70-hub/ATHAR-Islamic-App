import 'package:athar/core/database/athar_database.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/library/connectors/fiqh_connector.dart';
import 'package:athar/features/library/domain/library_search.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// قياس قابل للتكرار لمسارات الموسوعة الساخنة على بيانات كبيرة.
/// يطبع الأزمنة (وسيط 5 تشغيلات) ولا يفرض حدًا زمنيًا يتعلق بالجهاز؛
/// ما يُفرض هنا صحة النتائج وخطة الاستعلام فقط.
const _issues = 1000;
const _perIssue = 3;

Future<int> _medianMs(Future<Object?> Function() op) async {
  final runs = <int>[];
  for (var i = 0; i < 5; i++) {
    final sw = Stopwatch()..start();
    await op();
    runs.add(sw.elapsedMicroseconds);
  }
  runs.sort();
  return runs[2] ~/ 1000;
}

void main() {
  late AtharDatabase db;
  late FiqhRepository repo;
  late String sample;

  setUpAll(() async {
    db = AtharDatabase(NativeDatabase.memory());
    repo = FiqhRepository(db, 'owner-a');
    final src = await repo.addSource(title: 'مصدر اختبار');
    final c = Citation(src.id, page: '1');
    await db.transaction(() async {
      for (var i = 0; i < _issues; i++) {
        final issue = await repo.addIssue(
          title: 'مسألة اختبار $i',
          chapter: i.isEven ? 'taharah' : 'salah',
        );
        if (i == _issues ~/ 2) sample = issue.id;
        for (var p = 0; p < _perIssue; p++) {
          final pos = await repo.addPosition(
            issueId: issue.id,
            school: const [
              FiqhSchool.hanafi,
              FiqhSchool.maliki,
              FiqhSchool.shafii,
            ][p],
            position: 'قول اختبار $i-$p',
            quotedText: 'نص منقول اختبار $i-$p',
            citation: c,
          );
          if (p == 0) {
            await repo.addEvidence(
              issueId: issue.id,
              positionId: pos.id,
              kind: EvidenceKind.ijma,
              text: 'دليل اختبار $i',
              citation: c,
            );
          }
        }
      }
    });
  });

  tearDownAll(() => db.close());

  test('hot fiqh paths on ${_issues * _perIssue} positions', () async {
    final results = <String, int>{
      'issues(chapter)': await _medianMs(() => repo.issues(chapter: 'taharah')),
      'issues(query)': await _medianMs(() => repo.issues(query: 'اختبار 5')),
      'chapters()': await _medianMs(repo.chapters),
      'searchPositions': await _medianMs(
        () => repo.searchPositions('منقول اختبار 7'),
      ),
      'issueView': await _medianMs(() => repo.issueView(sample)),
      'connector search': await _medianMs(
        () =>
            FiqhConnector(() async => repo)
                .search(const LibraryQuery('اختبار')),
      ),
    };
    // ignore: avoid_print
    print(
      'PERF fiqh ${results.entries.map((e) => '${e.key}=${e.value}ms').join(' ')}',
    );

    expect((await repo.issues(chapter: 'taharah')).length, _issues ~/ 2);
    expect(await repo.chapters(), {
      'taharah': _issues ~/ 2,
      'salah': _issues ~/ 2,
    });
    // الاقتطاع في SQL يعيد أول النتائج نفسها بالترتيب نفسه.
    final all = await repo.issues(query: 'اختبار');
    final first = await repo.issues(query: 'اختبار', limit: 30);
    expect([for (final i in first) i.id], [for (final i in all.take(30)) i.id]);
    final allPos = await repo.searchPositions('منقول');
    final firstPos = await repo.searchPositions('منقول', limit: 30);
    expect(
      [for (final p in firstPos) p.id],
      [for (final p in allPos.take(30)) p.id],
    );
    final outcome = await FiqhConnector(() async => repo)
        .search(const LibraryQuery('اختبار'));
    expect(outcome.hits, hasLength(60));
    final view = (await repo.issueView(sample))!;
    expect(view.positions, hasLength(_perIssue));
    expect(view.evidences, hasLength(1));
  });

  test('hot lookups use their index, not a table scan', () async {
    Future<String> plan(String sql) async => [
      for (final r in await db.customSelect('EXPLAIN QUERY PLAN $sql').get())
        r.read<String>('detail'),
    ].join(' | ');

    expect(
      await plan("SELECT * FROM fiqh_positions WHERE issue_id = 'x'"),
      contains('USING INDEX fiqh_positions_issue'),
    );
    expect(
      await plan("SELECT * FROM fiqh_evidences WHERE issue_id = 'x'"),
      contains('USING INDEX fiqh_evidences_issue'),
    );
    expect(
      await plan("SELECT * FROM fiqh_issues WHERE chapter = 'taharah'"),
      contains('USING INDEX fiqh_issues_chapter'),
    );
    expect(
      await plan("SELECT * FROM fiqh_issues WHERE id = 'x'"),
      contains('USING INDEX'),
    );
  });
}
