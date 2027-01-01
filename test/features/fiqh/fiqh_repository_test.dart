import 'dart:convert';

import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/sync/remote_applier.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// بيانات اختبار محايدة («مسألة اختبار»، «قول اختبار»)؛ لا محتوى فقهي حقيقي.
void main() {
  late AtharDatabase db;
  late FiqhRepository repo;
  final now = DateTime.utc(2027, 1, 3, 10);

  setUp(() {
    db = AtharDatabase(NativeDatabase.memory());
    repo = FiqhRepository(db, 'owner-a', clock: () => now);
  });
  tearDown(() => db.close());

  Future<List<SyncOutboxData>> outbox(String entity) =>
      (db.select(db.syncOutbox)..where((o) => o.entity.equals(entity))).get();
  Future<List<ScholarlyRevision>> log(String entity) => (db.select(
    db.scholarlyRevisions,
  )..where((r) => r.entity.equals(entity))).get();

  Future<({String src, String issue})> seed() async {
    final src = await repo.addSource(title: 'مصدر اختبار', edition: 'ط1');
    final issue = await repo.addIssue(
      title: 'مسألة اختبار',
      chapter: 'taharah',
      keywords: 'كلمة اختبار',
    );
    return (src: src.id, issue: issue.id);
  }

  test('لا محتوى فقهي مضمّن: الموسوعة تبدأ فارغة', () async {
    expect(await repo.issues(), isEmpty);
    expect(await repo.chapters(), isEmpty);
    expect(await db.select(db.fiqhPositions).get(), isEmpty);
    expect(await db.select(db.fiqhEvidences).get(), isEmpty);
  });

  test('إنشاء مسألة وتعديلها يُسجَّلان ويُرسلان للمزامنة', () async {
    final s = await seed();
    expect((await repo.chapters()), {'taharah': 1});
    expect(await repo.issues(query: 'كلمة'), hasLength(1));
    expect(await repo.issues(chapter: 'salah'), isEmpty);
    final edited = await repo.updateIssue(
      s.issue,
      title: 'مسألة اختبار معدلة',
      chapter: 'salah',
    );
    expect(
      (edited.title, edited.chapter, edited.version),
      ('مسألة اختبار معدلة', 'salah', 2),
    );
    expect((await log(SyncEntity.fiqhIssues)).map((r) => r.action), [
      'create',
      'update',
    ]);
    expect(await outbox(SyncEntity.fiqhIssues), isNotEmpty);
  });

  test(
    'أقوال متعددة للمذهب الواحد ولعالم خارج المذاهب، كل قول بمصدره',
    () async {
      final s = await seed();
      final c = Citation(s.src, volume: '2', page: '14');
      await repo.addPosition(
        issueId: s.issue,
        school: FiqhSchool.hanafi,
        position: 'قول اختبار أ',
        quotedText: 'نص منقول أ',
        internalNote: 'رواية اختبار',
        citation: c,
      );
      await repo.addPosition(
        issueId: s.issue,
        school: FiqhSchool.hanafi,
        position: 'قول اختبار ب',
        quotedText: 'نص منقول ب',
        citation: c,
      );
      await repo.addPosition(
        issueId: s.issue,
        school: 'zahiri',
        position: 'قول اختبار ج',
        quotedText: 'نص منقول ج',
        citation: c,
      );
      await repo.addPosition(
        issueId: s.issue,
        scholar: 'عالم اختبار',
        position: 'قول اختبار د',
        quotedText: 'نص منقول د',
        citation: c,
      );
      final v = (await repo.issueView(s.issue))!;
      expect(v.positions, hasLength(4));
      expect(
        v.positions.where((p) => p.school == FiqhSchool.hanafi),
        hasLength(2),
        reason: 'a school is never collapsed into one position',
      );
      final p = v.positions.first;
      expect(
        (p.volume, p.page, v.sources[p.sourceId]!.edition),
        ('2', '14', 'ط1'),
      );
      expect(
        (await log(SyncEntity.fiqhPositions)).every((r) => r.sourceId == s.src),
        isTrue,
      );
      expect(await repo.searchPositions('منقول ب'), hasLength(1));
    },
  );

  test('لا قول بلا قائل ولا بلا مصدر موجود ولا بلا نص منقول', () async {
    final s = await seed();
    final c = Citation(s.src);
    expect(
      () => repo.addPosition(
        issueId: s.issue,
        position: 'قول',
        quotedText: 'نص',
        citation: c,
      ),
      throwsArgumentError,
    );
    expect(
      () => repo.addPosition(
        issueId: s.issue,
        school: 'Hanafi',
        position: 'قول',
        quotedText: 'نص',
        citation: c,
      ),
      throwsArgumentError,
    );
    await expectLater(
      repo.addPosition(
        issueId: s.issue,
        school: FiqhSchool.maliki,
        position: 'قول',
        quotedText: 'نص',
        citation: const Citation('no-such-source'),
      ),
      throwsStateError,
    );
    expect(
      () => repo.addPosition(
        issueId: s.issue,
        school: FiqhSchool.maliki,
        position: 'قول',
        quotedText: '  ',
        citation: c,
      ),
      throwsArgumentError,
    );
    expect(await db.select(db.fiqhPositions).get(), isEmpty);
  });

  test(
    'SQLite نفسها ترفض قولًا بلا مصدر ودليلًا قرآنيًا بلا آية صحيحة',
    () async {
      final s = await seed();
      Future<void> raw(String sql) => db.customStatement(sql);
      const base = "'x', 'owner-a', 0, 0";
      await expectLater(
        raw(
          'INSERT INTO fiqh_positions (id, owner_id, created_at, updated_at, '
          'issue_id, school, position, quoted_text, search_text) '
          "VALUES ($base, '${s.issue}', 'hanafi', 'ق', 'ن', 'ق')",
        ),
        throwsA(isA<SqliteException>()),
      );
      for (final (kind, key, hadith) in [
        ('quran', null, null),
        // SQLite يحد السورة 1–114 والآية 1–286 (كقيد v5)؛ عدد آيات كل سورة
        // يفحصه Dart (isValidAyahKey) والخادم (is_valid_ayah_key).
        ('quran', "'115:1'", null),
        ('quran', "'02:255'", null),
        ('hadith', null, null),
        ('fatwa', null, null),
      ]) {
        await expectLater(
          raw(
            'INSERT INTO fiqh_evidences (id, owner_id, created_at, updated_at, '
            'issue_id, kind, ayah_key, hadith_id, evidence_text, source_id) '
            "VALUES ($base, '${s.issue}', '$kind', ${key ?? 'NULL'}, "
            "${hadith ?? 'NULL'}, 'د', '${s.src}')",
          ),
          throwsA(isA<SqliteException>()),
          reason: '$kind $key',
        );
      }
    },
  );

  test('الأدلة: آية وحديث بمصدرهما وتخريجهما، مربوطة بالقول', () async {
    final s = await seed();
    final takhrij = await repo.addSource(title: 'مصدر تخريج اختبار');
    final h = await repo.addHadith(title: 'حديث اختبار', matn: 'متن اختبار');
    final p = await repo.addPosition(
      issueId: s.issue,
      school: FiqhSchool.shafii,
      position: 'قول',
      quotedText: 'نص',
      citation: Citation(s.src),
    );
    await repo.addEvidence(
      issueId: s.issue,
      positionId: p.id,
      kind: EvidenceKind.quran,
      ayahKey: '2:255',
      text: 'دليل اختبار',
      istidlal: 'وجه اختبار',
      citation: Citation(s.src, page: '3'),
    );
    await repo.addEvidence(
      issueId: s.issue,
      positionId: p.id,
      kind: EvidenceKind.hadith,
      hadithId: h.id,
      text: 'دليل اختبار',
      citation: Citation(s.src),
      takhrij: Citation(takhrij.id, volume: '1', page: '9'),
    );
    await repo.addEvidence(
      issueId: s.issue,
      kind: EvidenceKind.ijma,
      text: 'دليل اختبار عام',
      citation: Citation(s.src),
    );
    for (final bad in ['115:1', '1:8']) {
      expect(
        () => repo.addEvidence(
          issueId: s.issue,
          kind: EvidenceKind.quran,
          ayahKey: bad,
          text: 'د',
          citation: Citation(s.src),
        ),
        throwsArgumentError,
        reason: bad,
      );
    }
    expect(
      () => repo.addEvidence(
        issueId: s.issue,
        kind: EvidenceKind.quran,
        ayahKey: '2:287',
        text: 'د',
        citation: Citation(s.src),
      ),
      throwsArgumentError,
    );
    expect(
      () => repo.addEvidence(
        issueId: s.issue,
        kind: EvidenceKind.hadith,
        text: 'د',
        citation: Citation(s.src),
      ),
      throwsArgumentError,
    );
    final v = (await repo.issueView(s.issue))!;
    expect(v.evidencesOf(p.id).map((e) => e.kind), ['quran', 'hadith']);
    expect(v.evidencesOf(null).single.kind, 'ijma');
    final he = v.evidencesOf(p.id).last;
    expect(v.hadiths[he.hadithId]!.title, 'حديث اختبار');
    expect(
      (v.sources[he.takhrijSourceId]!.title, he.takhrijPage),
      ('مصدر تخريج اختبار', '9'),
    );
    expect(await repo.issuesCiting(ayahKey: '2:255'), hasLength(1));
    expect(await repo.issuesCiting(hadithId: h.id), hasLength(1));
    expect(await repo.issuesCiting(ayahKey: '2:256'), isEmpty);
  });

  test('الترجيح تحرير بشري لا يظهر قبل اعتماده، والتحليل موسوم', () async {
    final s = await seed();
    await repo.addEditorialNote(
      issueId: s.issue,
      kind: EditorialKind.analysis,
      body: 'تحليل اختبار',
    );
    final t = await repo.addEditorialNote(
      issueId: s.issue,
      kind: EditorialKind.tarjih,
      body: 'ترجيح اختبار',
      citation: Citation(s.src),
    );
    var v = (await repo.issueView(s.issue))!;
    expect(v.editorial.map((n) => n.kind), ['analysis']);
    expect((await repo.myPendingTarjih(s.issue)).single.id, t.id);
    await db.customStatement(
      "UPDATE fiqh_editorial_notes SET status = 'approved' WHERE id = ?",
      [t.id],
    );
    v = (await repo.issueView(s.issue))!;
    expect(v.editorial.map((n) => n.kind), ['analysis', 'tarjih']);
    expect(
      () => repo.addEditorialNote(issueId: s.issue, kind: 'auto', body: 'x'),
      throwsArgumentError,
    );
  });

  test(
    'المراجعة: إرسال وإرجاع، والمعتمد لا يُعدَّل ولا يُحذف على الجهاز',
    () async {
      final s = await seed();
      await repo.submitForReview(SyncEntity.fiqhIssues, s.issue);
      expect((await repo.issue(s.issue))!.status, ScholarlyStatus.inReview);
      await repo.returnToDraft(SyncEntity.fiqhIssues, s.issue);
      await repo.submitForReview(SyncEntity.fiqhIssues, s.issue);
      await db.customStatement(
        "UPDATE fiqh_issues SET status = 'approved' WHERE id = ?",
        [s.issue],
      );
      await expectLater(
        repo.updateIssue(s.issue, title: 'تغيير', chapter: 'taharah'),
        throwsStateError,
      );
      await expectLater(
        repo.delete(SyncEntity.fiqhIssues, s.issue),
        throwsStateError,
      );
      expect((await log(SyncEntity.fiqhIssues)).map((r) => r.action), [
        'create',
        'submit',
        'return_to_draft',
        'submit',
      ]);
    },
  );

  test('حذف منطقي لمسودة: تختفي وتُرسل حذفًا', () async {
    final s = await seed();
    await repo.delete(SyncEntity.fiqhIssues, s.issue);
    expect(await repo.issue(s.issue), isNull);
    expect((await outbox(SyncEntity.fiqhIssues)).last.op, SyncOp.delete);
  });

  test('مسودة غيري خاصة، ومعتمده يُقرأ', () async {
    final s = await seed();
    final other = FiqhRepository(db, 'owner-b', clock: () => now);
    expect(await other.issue(s.issue), isNull);
    await db.customStatement(
      "UPDATE fiqh_issues SET status = 'approved' WHERE id = ?",
      [s.issue],
    );
    expect((await other.issue(s.issue))!.title, 'مسألة اختبار');
    await expectLater(
      other.addPosition(
        issueId: s.issue,
        school: FiqhSchool.hanbali,
        position: 'قول',
        quotedText: 'نص',
        citation: Citation(s.src),
      ),
      throwsStateError,
      reason: "owner-a's draft source is not visible to owner-b",
    );
  });

  group('المزامنة ودون اتصال', () {
    Map<String, dynamic> j(DataClass d) =>
        jsonDecode(jsonEncode(d.toJson())) as Map<String, dynamic>;

    test('المعتمد من غيري يُحفظ محليًا ويُقرأ دون اتصال، ولا يُدفع', () async {
      final s = await seed();
      final p = await repo.addPosition(
        issueId: s.issue,
        school: FiqhSchool.hanafi,
        position: 'قول',
        quotedText: 'نص',
        citation: Citation(s.src),
      );
      final db2 = AtharDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final applier = RemoteApplier(db2, 'owner-b', clock: () => now);
      for (final (entity, row) in [
        (SyncEntity.scholarlySources, (await repo.source(s.src))!),
        (SyncEntity.fiqhIssues, (await repo.issue(s.issue))!),
        (SyncEntity.fiqhPositions, p),
      ]) {
        expect(
          await applier.apply(entity, j(row)..['status'] = 'approved'),
          RemoteOutcome.sharedApproved,
        );
      }
      final offline = FiqhRepository(db2, 'owner-b', clock: () => now);
      final v = (await offline.issueView(s.issue))!;
      expect(v.positions.single.quotedText, 'نص');
      expect(v.sources[s.src]!.title, 'مصدر اختبار');
      expect(await db2.select(db2.syncOutbox).get(), isEmpty);
    });

    test(
      'سحب الاعتماد يزيل النسخة المحلية، وسجلي لا يضيع عند التعارض',
      () async {
        final s = await seed();
        final issue = j((await repo.issue(s.issue))!);
        final db2 = AtharDatabase(NativeDatabase.memory());
        addTearDown(db2.close);
        final applier = RemoteApplier(db2, 'owner-b', clock: () => now);
        await applier.apply(SyncEntity.fiqhIssues, {
          ...issue,
          'status': 'approved',
        });
        expect(await db2.select(db2.fiqhIssues).get(), hasLength(1));
        await applier.apply(SyncEntity.fiqhIssues, {
          ...issue,
          'status': 'in_review',
          'version': 2,
        });
        expect(await db2.select(db2.fiqhIssues).get(), isEmpty);

        // نسختي الأحدث محليًا تبقى أمام نسخة أقدم من الخادم.
        final mine = RemoteApplier(db, 'owner-a', clock: () => now);
        await repo.updateIssue(s.issue, title: 'أحدث', chapter: 'taharah');
        await mine.apply(SyncEntity.fiqhIssues, issue);
        expect((await repo.issue(s.issue))!.title, 'أحدث');
      },
    );
  });
}
