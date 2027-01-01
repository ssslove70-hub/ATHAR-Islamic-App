import 'dart:convert';

import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/sync/remote_applier.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/isnad/domain/isnad_chain.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// بيانات اختبار محايدة؛ لا إسناد ولا ترجمة حقيقية.
void main() {
  late AtharDatabase db;
  late IsnadRepository repo;
  var now = DateTime.utc(2026, 12, 29, 10);

  setUp(() {
    db = AtharDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 29, 10);
    repo = IsnadRepository(db, 'owner-a', clock: () => now);
  });
  tearDown(() => db.close());

  Future<List<SyncOutboxData>> outbox(String entity) =>
      (db.select(db.syncOutbox)..where((o) => o.entity.equals(entity))).get();

  // ثلاثة طرق عن مدار واحد.
  Future<
    ({String hadith, Map<String, String> n, String src, List<String> isnads})
  >
  seed() async {
    final src = await repo.addSource(title: 'مصدر اختبار', edition: 'ط1');
    final n = <String, String>{};
    for (final k in ['a', 'b', 't1', 't2', 'm', 's']) {
      n[k] = (await repo.addNarrator(name: 'راو $k')).id;
    }
    final h = await repo.addHadith(title: 'حديث اختبار', matn: 'نَصُّ اختبارٍ');
    final isnads = <String>[];
    for (final path in [
      ['a', 't1', 'm', 's'],
      ['b', 't2', 'm', 's'],
    ]) {
      final i = await repo.addIsnad(
        hadithId: h.id,
        citation: Citation(src.id, volume: '1', page: '10', number: '5'),
        rawText: 'حدثنا ${path.map((k) => 'راو $k').join(' عن ')}',
        chain: [
          for (final k in path)
            ChainLink(name: 'راو $k', form: 'عن', narratorId: n[k]),
        ],
        matnText: 'لفظ ${path.first}',
      );
      isnads.add(i.id);
    }
    return (hadith: h.id, n: n, src: src.id, isnads: isnads);
  }

  test('ترتيب الرواة يُحفظ في فهرس المواضع كما في السلسلة', () async {
    final s = await seed();
    final pos =
        await (db.select(db.isnadPositions)
              ..where((p) => p.isnadId.equals(s.isnads.first))
              ..orderBy([(p) => OrderingTerm.asc(p.position)]))
            .get();
    expect(pos.map((p) => p.narratorId), [
      s.n['a'],
      s.n['t1'],
      s.n['m'],
      s.n['s'],
    ]);
  });

  test('نص الإسناد يُحفظ كما أُدخل حرفًا بحرف', () async {
    final s = await seed();
    final src = (await repo.sources()).single;
    const raw = '  حَدَّثَنَا راو أ ،  عن راو ب  ';
    final i = await repo.addIsnad(
      hadithId: s.hadith,
      citation: Citation(src.id),
      rawText: raw,
      chain: const [
        ChainLink(name: 'راو أ'),
        ChainLink(name: 'راو ب'),
      ],
    );
    expect(i.rawText, raw);
    expect(i.provenance, Provenance.transmitted);
  });

  test('طرق متعددة ومدار مقترح آليًا دون اعتماد', () async {
    final s = await seed();
    final g = await repo.graphOf(s.hadith);
    expect(g.routes, hasLength(2));
    expect(g.madarCandidates.first.node.key, s.n['m']);
    // الاقتراح لا يُكتب في القاعدة.
    expect(await db.select(db.madars).get(), isEmpty);
  });

  test('المدار الموثق يحتاج مصدرًا ووجهًا وراويًا من طرق الحديث', () async {
    final s = await seed();
    expect(
      () => repo.addMadar(
        hadithId: s.hadith,
        narratorId: s.n['m']!,
        rationale: ' ',
        citation: Citation(s.src),
      ),
      throwsArgumentError,
    );
    final other = await repo.addNarrator(name: 'راو خارج');
    await expectLater(
      repo.addMadar(
        hadithId: s.hadith,
        narratorId: other.id,
        rationale: 'وجه',
        citation: Citation(s.src),
      ),
      throwsStateError,
    );
    final m = await repo.addMadar(
      hadithId: s.hadith,
      narratorId: s.n['m']!,
      rationale: 'وجه الاختيار',
      criticQuote: 'قول ناقد للاختبار',
      citation: Citation(s.src, volume: '2', page: '33'),
    );
    expect(m.status, ScholarlyStatus.draft);
    expect((await repo.hadithsOfMadar(s.n['m']!)).single.id, s.hadith);
  });

  test('الترجمة لا تُحفظ دون مصدرها', () async {
    expect(
      () => repo.addNarrator(name: 'راو', bio: 'ترجمة'),
      throwsArgumentError,
    );
    final src = await repo.addSource(title: 'كتاب رجال للاختبار');
    final n = await repo.addNarrator(
      name: 'راو',
      bio: 'ترجمة',
      bioSource: Citation(src.id, page: '4'),
    );
    expect((n.sourceId, n.page), (src.id, '4'));
  });

  test(
    'البحث: المتن والراوي والصحابي والشيخ والتلميذ والمصدر والمشترك',
    () async {
      final s = await seed();
      expect((await repo.searchByMatn('نص اختبار')).single.id, s.hadith);
      expect((await repo.searchByMatn('لفظ a')).single.id, s.hadith);
      expect((await repo.searchNarrators('راو m')).single.id, s.n['m']);
      expect((await repo.hadithsOfSahabi(s.n['s']!)).single.id, s.hadith);
      expect(await repo.hadithsOfSahabi(s.n['m']!), isEmpty);
      expect(
        (await repo.hadithsOfPair(s.n['t1']!, s.n['m']!)).single.id,
        s.hadith,
      );
      expect(await repo.hadithsOfPair(s.n['m']!, s.n['t1']!), isEmpty);
      expect((await repo.hadithsOfSource(s.src)).single.id, s.hadith);
      expect(
        (await repo.sharedNarratorsOf(s.isnads.toSet()))
            .map((n) => n.id)
            .toSet(),
        {s.n['m'], s.n['s']},
      );
    },
  );

  test('التنقل: شيوخ الراوي وتلاميذه وأسانيده', () async {
    final s = await seed();
    final links = await repo.linksOf(s.n['m']!);
    expect(links.shaykhs.map((n) => n.id), [s.n['s']]);
    expect(links.students.map((n) => n.id).toSet(), {s.n['t1'], s.n['t2']});
    expect(
      (await repo.isnadsOfNarrator(s.n['m']!)).map((i) => i.id).toSet(),
      s.isnads.toSet(),
    );
  });

  test('كل تغيير: سجل واحد في sync_outbox وسجل مراجعة علمية', () async {
    final s = await seed();
    expect(await outbox(SyncEntity.isnads), hasLength(2));
    expect(await outbox(SyncEntity.narrators), hasLength(6));
    final rev = await repo.revisionsOf(SyncEntity.isnads, s.isnads.first);
    expect(rev.map((r) => r.action), ['create']);
    expect(rev.single.sourceId, s.src);
  });

  test(
    'الحالة: مسودة ← مراجعة ← مسودة محليًا فقط؛ لا اعتماد من الجهاز',
    () async {
      final s = await seed();
      await repo.submitForReview(SyncEntity.hadiths, s.hadith);
      expect((await repo.hadith(s.hadith))!.status, ScholarlyStatus.inReview);
      await expectLater(
        repo.submitForReview(SyncEntity.hadiths, s.hadith),
        throwsStateError,
      );
      await repo.returnToDraft(SyncEntity.hadiths, s.hadith);
      expect((await repo.hadith(s.hadith))!.status, ScholarlyStatus.draft);
      // لا واجهة لكتابة «معتمد»، والمعتمد (من الخادم) لا يُعدّل ولا يُحذف.
      await db.customStatement(
        "UPDATE narrators SET status = 'approved' WHERE id = ?",
        [s.n['a']],
      );
      await expectLater(
        repo.updateNarrator(s.n['a']!, name: 'تغيير'),
        throwsStateError,
      );
      await expectLater(
        repo.delete(SyncEntity.narrators, s.n['a']!),
        throwsStateError,
      );
    },
  );

  test('تعديل ما في المراجعة يعيده مسودة', () async {
    final s = await seed();
    await repo.submitForReview(SyncEntity.narrators, s.n['b']!);
    final n = await repo.updateNarrator(
      s.n['b']!,
      name: 'راو b معدل',
      note: 'تصحيح الاسم',
    );
    expect(n.status, ScholarlyStatus.draft);
    expect(n.version, 3);
  });

  test('لا يعدل المستخدم سجلات غيره', () async {
    final s = await seed();
    final other = IsnadRepository(db, 'owner-b', clock: () => now);
    await expectLater(
      other.updateNarrator(s.n['a']!, name: 'x'),
      throwsStateError,
    );
    // ولا يرى مسودات غيره.
    expect(await other.hadith(s.hadith), isNull);
    expect(await other.searchNarrators('راو'), isEmpty);
  });

  test('تحرير السلسلة يغير المواضع ويبقي النص الأصلي، ومصدرها تحرير', () async {
    final s = await seed();
    final before = (await repo.isnadsOf(s.hadith)).first;
    final i = await repo.updateChain(before.id, [
      const ChainLink(name: 'راو a'),
      ...decodeChain(before.chain).skip(1),
    ], note: 'فك ربط لمراجعة الهوية');
    expect(i.rawText, before.rawText);
    expect(i.provenance, Provenance.editorial);
    expect((await repo.isnadsOfNarrator(s.n['a']!)), isEmpty);
  });

  test('الدمج صريح فقط: بيان ومصدر، ويعيد ربط الأسانيد', () async {
    final s = await seed();
    final dup = await repo.addNarrator(name: 'راو m');
    expect(dup.id, isNot(s.n['m'])); // الاسم نفسه لا يدمج.
    final h = await repo.addHadith(title: 'حديث اختبار 2', matn: 'نص ثان');
    await repo.addIsnad(
      hadithId: h.id,
      citation: Citation(s.src),
      rawText: 'حدثنا راو m',
      chain: [ChainLink(name: 'راو m', narratorId: dup.id)],
    );
    expect(
      () => repo.mergeNarrator(
        dup.id,
        s.n['m']!,
        note: ' ',
        citation: Citation(s.src),
      ),
      throwsArgumentError,
    );
    await repo.mergeNarrator(
      dup.id,
      s.n['m']!,
      note: 'ثبت أنهما واحد',
      citation: Citation(s.src),
    );
    expect((await repo.narrator(dup.id))!.mergedInto, s.n['m']);
    expect(
      (await repo.hadithsOfNarrator(s.n['m']!)).map((x) => x.id),
      contains(h.id),
    );
    expect((await repo.searchNarrators('راو m')).map((n) => n.id), [s.n['m']]);
  });

  test('الحذف منطقي ويزيل المواضع ويُدفع حذفًا', () async {
    final s = await seed();
    await repo.delete(SyncEntity.isnads, s.isnads.first, note: 'مكرر');
    expect(await repo.isnadsOf(s.hadith), hasLength(1));
    expect(
      await (db.select(
        db.isnadPositions,
      )..where((p) => p.isnadId.equals(s.isnads.first))).get(),
      isEmpty,
    );
    expect((await outbox(SyncEntity.isnads)).last.op, SyncOp.delete);
  });

  group('المزامنة', () {
    Map<String, dynamic> j(DataClass d) =>
        jsonDecode(jsonEncode(d.toJson())) as Map<String, dynamic>;

    test('محتوى معتمد لغيري يُقرأ ويبني المواضع، ولا يُدفع', () async {
      final s = await seed();
      final db2 = AtharDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final applier = RemoteApplier(db2, 'owner-b', clock: () => now);
      final isnad = (await repo.isnadsOf(s.hadith)).first;
      final approved = j(isnad)..['status'] = 'approved';
      expect(
        await applier.apply(SyncEntity.isnads, approved),
        RemoteOutcome.sharedApproved,
      );
      expect(await db2.select(db2.isnadPositions).get(), hasLength(4));
      expect(await db2.select(db2.syncOutbox).get(), isEmpty);
      // مكرر: لا تكرار.
      await applier.apply(SyncEntity.isnads, approved);
      expect(await db2.select(db2.isnads).get(), hasLength(1));
      expect(await db2.select(db2.isnadPositions).get(), hasLength(4));
    });

    test('مسودة غيري لا تُكتب، وسحب الاعتماد يزيل النسخة المحلية', () async {
      final s = await seed();
      final db2 = AtharDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final applier = RemoteApplier(db2, 'owner-b', clock: () => now);
      final isnad = j((await repo.isnadsOf(s.hadith)).first);
      expect(
        await applier.apply(SyncEntity.isnads, isnad),
        RemoteOutcome.sharedWithdrawn,
      );
      expect(await db2.select(db2.isnads).get(), isEmpty);
      await applier.apply(SyncEntity.isnads, {...isnad, 'status': 'approved'});
      await applier.apply(SyncEntity.isnads, {
        ...isnad,
        'status': 'draft',
        'version': 2,
      });
      expect(await db2.select(db2.isnads).get(), isEmpty);
      expect(await db2.select(db2.isnadPositions).get(), isEmpty);
    });

    test('سجلي من جهاز آخر: الأحدث يفوز ولا يضيع ولا يتكرر', () async {
      final s = await seed();
      final applier = RemoteApplier(db, 'owner-a', clock: () => now);
      final n = j((await repo.narrator(s.n['a']!))!);
      // الخادم يحمل نسخة أحدث (اعتُمدت).
      final newer = {...n, 'name': 'راو a', 'status': 'approved', 'version': 5};
      expect(
        await applier.apply(SyncEntity.narrators, newer),
        RemoteOutcome.replaced,
      );
      expect((await repo.narrator(s.n['a']!))!.status, 'approved');
      expect(await db.select(db.narrators).get(), hasLength(6));
      // نسخة أقدم لا تحل محلها.
      expect(
        await applier.apply(SyncEntity.narrators, n),
        RemoteOutcome.keptLocal,
      );
      expect((await repo.narrator(s.n['a']!))!.version, 5);
    });

    test('إسناد وارد بسلسلة تالفة يُرفض ولا يكتب شيئًا', () async {
      final s = await seed();
      final db2 = AtharDatabase(NativeDatabase.memory());
      addTearDown(db2.close);
      final applier = RemoteApplier(db2, 'owner-b', clock: () => now);
      final bad = {
        ...j((await repo.isnadsOf(s.hadith)).first),
        'status': 'approved',
        'chain': '[]',
      };
      await expectLater(
        applier.apply(SyncEntity.isnads, bad),
        throwsFormatException,
      );
      expect(await db2.select(db2.isnads).get(), isEmpty);
    });
  });

  test('يعمل كله دون اتصال: القاعدة المحلية وحدها', () async {
    // لا ناقل مزامنة هنا إطلاقًا: الإدخال والبحث والتحليل محلية.
    final s = await seed();
    expect((await repo.graphOf(s.hadith)).shared, isNotEmpty);
    expect(await outbox(SyncEntity.hadiths), isNotEmpty);
  });
}
