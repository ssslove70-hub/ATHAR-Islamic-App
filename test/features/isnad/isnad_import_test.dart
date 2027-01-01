import 'dart:convert';

import 'package:athar/core/data/user_data.dart';
import 'package:athar/core/database/athar_database.dart';
import 'package:athar/features/isnad/data/isnad_import.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/isnad/domain/isnad_chain.dart';
import 'package:athar/features/isnad/domain/isnad_import_format.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// بيانات محايدة للاختبار فقط: لا تمثل رواة ولا أحاديث ولا كتبًا.
Map<String, Object?> _valid() => {
  'format': importFormat,
  'version': importVersion,
  'label': 'ملف اختبار',
  'sources': [
    {'ref': 's1', 'title': 'مصدر اختبار', 'edition': 'طبعة اختبار'},
  ],
  'narrators': [
    {
      'ref': 'n1',
      'name': 'راوي أ',
      'tabaqa': 3,
      'bio': 'ترجمة اختبار',
      'bioCitation': {'source': 's1', 'volume': '1', 'page': '10'},
    },
    {'ref': 'n2', 'name': 'راوي ب'},
    {'ref': 'n3', 'name': 'راوي ب'},
  ],
  'hadiths': [
    {'ref': 'h1', 'title': 'حديث اختبار', 'matn': 'نص اختبار'},
    {'ref': 'h2', 'title': 'حديث اختبار 2', 'matn': 'نص اختبار آخر'},
  ],
  'isnads': [
    {
      'ref': 'i1',
      'hadith': 'h1',
      'citation': {'source': 's1', 'page': '20', 'number': '5'},
      'rawText': 'حَدَّثَنَا راوي أ، عَنْ راوي ب',
      'chain': [
        {'name': 'راوي أ', 'form': 'حدثنا', 'narrator': 'n1'},
        {'name': 'راوي ب', 'form': 'عن'},
      ],
    },
  ],
  'madars': [
    {
      'hadith': 'h1',
      'narrator': 'n1',
      'rationale': 'وجه اختبار',
      'citation': {'source': 's1', 'page': '21'},
    },
  ],
  'relations': [
    {
      'hadith': 'h1',
      'related': 'h2',
      'kind': 'shahid',
      'citation': {'source': 's1', 'page': '22'},
    },
  ],
  'criticStatements': [
    {
      'narrator': 'n1',
      'critic': 'ناقد اختبار',
      'statement': 'قول اختبار',
      'citation': {'source': 's1', 'page': '23'},
    },
  ],
  'narratorLinks': [
    {
      'shaykh': 'n2',
      'student': 'n1',
      'citation': {'source': 's1', 'page': '24'},
    },
  ],
};

void main() {
  late AtharDatabase db;
  late IsnadRepository repo;
  const owner = 'owner-import';

  setUp(() {
    db = AtharDatabase(NativeDatabase.memory());
    repo = IsnadRepository(db, owner);
  });
  tearDown(() => db.close());

  Future<int> rows(String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS c FROM $table').getSingle())
          .read<int>('c');

  test(
    'a valid file is reported, then imported as drafts with citations',
    () async {
      final report = checkImport(jsonEncode(_valid()));
      expect(report.errors, isEmpty);
      expect(report.counts, {
        'sources': 1,
        'narrators': 3,
        'hadiths': 2,
        'isnads': 1,
        'madars': 1,
        'relations': 1,
        'criticStatements': 1,
        'narratorLinks': 1,
        'ayahHadithLinks': 0,
        'fiqhIssues': 0,
        'fiqhPositions': 0,
        'fiqhEvidences': 0,
      });
      // الاسمان المتطابقان تنبيه للمراجع، والحلقة غير المربوطة تبقى كما كُتبت.
      expect(
        report.warnings.map((w) => w.message),
        contains(contains('same name')),
      );
      expect(
        report.warnings.map((w) => w.path),
        contains('isnads[0].chain[1]'),
      );

      final result = await IsnadImporter(repo)
          .apply(report, label: 'ملف اختبار');
      expect(result.total, 11);

      final isnad = await db.select(db.isnads).getSingle();
      expect(
        isnad.rawText,
        'حَدَّثَنَا راوي أ، عَنْ راوي ب',
        reason: 'verbatim',
      );
      expect(isnad.provenance, Provenance.transmitted);
      expect(isnad.status, ScholarlyStatus.draft);
      expect((isnad.page, isnad.number), ('20', '5'));
      final chain = decodeChain(isnad.chain);
      expect(chain[0].narratorId, isNotNull);
      expect(chain[1].narratorId, isNull, reason: 'no linking by name');

      final narrators = await db.select(db.narrators).get();
      expect(narrators, hasLength(3), reason: 'same names stay separate');
      expect(narrators.every((n) => n.status == ScholarlyStatus.draft), isTrue);
      expect(narrators.firstWhere((n) => n.name == 'راوي أ').page, '10');

      final statement = await db.select(db.criticStatements).getSingle();
      expect(statement.statement, 'قول اختبار');
      expect(statement.page, '23');
      expect(await rows('narrator_links'), 1);
      expect(await rows('madars'), 1);
      expect(await rows('hadith_relations'), 1);

      final imports = await (db.select(
        db.scholarlyRevisions,
      )..where((r) => r.action.equals('import'))).get();
      expect(imports, hasLength(11));
      expect(imports.every((r) => r.note == 'ملف اختبار'), isTrue);
      // كل سجل في الـoutbox للمزامنة، باسم المستخدم.
      final outbox = await db.select(db.syncOutbox).get();
      expect(outbox.where((o) => o.entity == SyncEntity.isnads), hasLength(1));
      expect(outbox.every((o) => o.ownerId == owner), isTrue);
    },
  );

  test(
    'a record without its source is an error and nothing is imported',
    () async {
      final f = _valid();
      ((f['isnads']! as List).first as Map).remove('citation');
      ((f['narrators']! as List).first as Map).remove('bioCitation');
      final report = checkImport(jsonEncode(f));
      expect(report.ok, isFalse);
      expect(
        report.errors.map((e) => e.path),
        containsAll(['isnads[0].citation', 'narrators[0].bioCitation']),
      );
      await expectLater(IsnadImporter(repo).apply(report), throwsStateError);
      expect(await rows('hadiths'), 0);
    },
  );

  test(
    'unknown refs, bad values and a madar outside the routes are errors',
    () {
      final f = _valid();
      ((f['isnads']! as List).first as Map)['hadith'] = 'h9';
      ((f['narrators']! as List).first as Map)['tabaqa'] = 40;
      ((f['relations']! as List).first as Map)['kind'] = 'other';
      ((f['madars']! as List).first as Map)['narrator'] = 'n2';
      (f['isnads']! as List).add({
        'ref': 'i2',
        'hadith': 'h2',
        'citation': {'source': 's1'},
        'rawText': 'نص',
        'chain': [],
      });
      final paths = checkImport(jsonEncode(f)).errors
          .map((e) => e.path)
          .toList();
      expect(
        paths,
        containsAll([
          'isnads[0].hadith',
          'narrators[0].tabaqa',
          'relations[0].kind',
          'madars[0].narrator',
          'isnads[1].chain',
        ]),
      );
    },
  );

  test('broken JSON, wrong format and duplicate refs are reported', () {
    expect(checkImport('{').errors.single.path, r'$');
    final f = _valid()..['format'] = 'x';
    (f['sources']! as List).add({'ref': 's1', 'title': 'مكرر'});
    final paths = checkImport(jsonEncode(f)).errors.map((e) => e.path);
    expect(paths, containsAll(['format', 'sources[1].ref']));
  });

  test('a failure during apply rolls back the whole file', () async {
    final f = _valid();
    // مرجع إلى سجل «موجود» ليس على الجهاز: يجتاز فحص الصيغة ويفشل عند الكتابة.
    (f['hadiths']! as List).clear();
    (f['madars']! as List).clear();
    (f['relations']! as List).clear();
    ((f['isnads']! as List).first as Map)['hadith'] =
        'id:9b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c';
    final report = checkImport(jsonEncode(f));
    expect(report.errors, isEmpty);
    await expectLater(IsnadImporter(repo).apply(report), throwsStateError);
    for (final t in [
      'scholarly_sources',
      'narrators',
      'isnads',
      'critic_statements',
      'scholarly_revisions',
      'sync_outbox',
    ]) {
      expect(await rows(t), 0, reason: t);
    }
  });

  test('new routes can cite records already on the device', () async {
    final source = await repo.addSource(title: 'مصدر قائم');
    final hadith = await repo.addHadith(title: 'حديث قائم', matn: 'نص قائم');
    final report = checkImport(
      jsonEncode({
        'format': importFormat,
        'version': importVersion,
        'isnads': [
          {
            'ref': 'x',
            'hadith': 'id:${hadith.id}',
            'citation': {'source': 'id:${source.id}', 'page': '3'},
            'rawText': 'نص إسناد اختبار',
            'chain': [
              {'name': 'راوي أ'},
            ],
          },
        ],
      }),
    );
    expect(report.errors, isEmpty);
    await IsnadImporter(repo).apply(report);
    final isnad = await db.select(db.isnads).getSingle();
    expect((isnad.hadithId, isnad.sourceId), (hadith.id, source.id));
  });

  test('ayah links: checked as surah:ayah with a source, then saved as drafts', () async {
    final bad = _valid()
      ..['ayahHadithLinks'] = [
        {'ayah': '2-255', 'hadith': 'h1', 'citation': {'source': 's1'}},
        {'ayah': '115:1', 'hadith': 'h1', 'citation': {'source': 's1'}},
        {'ayah': '2:255', 'hadith': 'h9', 'citation': {'source': 's1'}},
        {'ayah': '2:255', 'hadith': 'h1'},
      ];
    final r = checkImport(jsonEncode(bad));
    expect(r.ok, isFalse);
    expect(
      r.errors.map((e) => e.path),
      containsAll([
        'ayahHadithLinks[0].ayah',
        'ayahHadithLinks[1].ayah',
        'ayahHadithLinks[2].hadith',
        'ayahHadithLinks[3].citation',
      ]),
    );

    final good = _valid()
      ..['ayahHadithLinks'] = [
        {
          'ayah': '2:255',
          'hadith': 'h1',
          'note': 'وجه اختبار',
          'citation': {'source': 's1', 'volume': '1', 'page': '30'},
        },
      ];
    final report = checkImport(jsonEncode(good));
    expect(report.errors, isEmpty);
    expect(report.counts['ayahHadithLinks'], 1);
    await IsnadImporter(repo).apply(report, label: 'ملف اختبار');
    final links = await db.select(db.ayahHadithLinks).get();
    expect(links, hasLength(1));
    expect((links.single.ayahKey, links.single.page), ('2:255', '30'));
    expect(links.single.status, 'draft');
    final found = await repo.hadithsOfAyah('2:255');
    expect(found.single.hadith.title, 'حديث اختبار');
    expect(
      await db.customSelect(
        "SELECT * FROM sync_outbox WHERE entity = 'ayah_hadith_links'",
      ).get(),
      hasLength(1),
    );
  });
}
