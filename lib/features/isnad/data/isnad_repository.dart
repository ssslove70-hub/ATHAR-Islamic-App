import 'package:drift/drift.dart';

import '../../../core/data/ids.dart';
import '../../../core/data/user_data.dart';
import '../../../core/database/athar_database.dart';
import '../../quran/domain/ayah_counts.dart';
import '../domain/arabic_normalize.dart';
import '../domain/isnad_chain.dart';
import '../domain/isnad_graph.dart';
import 'isnad_sync.dart';

// موسوعة المسائل الفقهية: تستعمل مساعدات هذا المستودع نفسها (السجل والعزو
// والرؤية والمراجعة) دون نسخها.
part '../../fiqh/data/fiqh_repository.dart';

/// حالة سجل علمي. «معتمد» و«مردود» قراران على الخادم فقط (PR #8)؛ الجهاز
/// ينقل بين المسودة والمراجعة.
abstract final class ScholarlyStatus {
  static const draft = 'draft';
  static const inReview = 'in_review';
  static const approved = 'approved';
  static const rejected = 'rejected';
}

/// مصدر البيانات في الإسناد: منقول، أو استخراج آلي، أو تحرير علمي.
abstract final class Provenance {
  static const transmitted = 'transmitted';
  static const automated = 'automated';
  static const editorial = 'editorial';
}

/// عزو إلى موضع في مصدر.
class Citation {
  const Citation(this.sourceId, {this.volume, this.page, this.number});

  final String sourceId;
  final String? volume;
  final String? page;
  final String? number;
}

/// وحدة شجرة الأسانيد ومداراتها: إدخال وتحرير وبحث، دون إنترنت.
///
/// - يرى المستخدم مسوداته ومراجعاته، وكل محتوى معتمد من غيره.
/// - يعدّل ما أنشأه فقط، ولا يعدّل معتمدًا (يُسحب الاعتماد على الخادم).
/// - كل تغيير يُسجل في `scholarly_revisions` وفي `sync_outbox` في معاملة
///   واحدة.
/// - لا يُدمج راويان إلا بأمر صريح مع بيان ([mergeNarrator]).
class IsnadRepository extends UserDataRepository {
  IsnadRepository(super.db, super.ownerId, {super.clock});

  // --------------------------------------------------------------- قراءة
  String get _visible =>
      "(owner_id = ? OR status = 'approved') AND deleted_at IS NULL";

  Future<List<T>> _query<T extends DataClass>(
    TableInfo<Table, T> t,
    String where,
    List<Object> args, {
    String order = 'updated_at DESC',
    int? limit,
  }) async {
    final rows = await db
        .customSelect(
          'SELECT * FROM ${t.actualTableName} WHERE $_visible AND ($where) '
          'ORDER BY $order${limit == null ? '' : ' LIMIT ?'}',
          variables: [
            Variable.withString(ownerId),
            for (final a in args) Variable(a),
            if (limit != null) Variable.withInt(limit),
          ],
          readsFrom: {t},
        )
        .get();
    return [for (final r in rows) await t.map(r.data)];
  }

  Future<List<Hadith>> allHadiths() => _query(db.hadiths, '1', const []);

  Future<Hadith?> hadith(String id) async =>
      (await _query(db.hadiths, 'id = ?', [id])).firstOrNull;

  Future<Narrator?> narrator(String id) async =>
      (await _query(db.narrators, 'id = ?', [id])).firstOrNull;

  Future<ScholarlySource?> source(String id) async =>
      (await _query(db.scholarlySources, 'id = ?', [id])).firstOrNull;

  Future<List<ScholarlySource>> sources([String q = '']) => _query(
    db.scholarlySources,
    'search_text LIKE ?',
    ['%${normalizeArabic(q)}%'],
    order: 'title',
  );

  /// رواة بالاسم أو الكنية أو النسبة (بعد التطبيع). المدموجون مستبعدون.
  Future<List<Narrator>> searchNarrators(String q) => _query(
    db.narrators,
    'merged_into IS NULL AND search_name LIKE ?',
    ['%${normalizeArabic(q)}%'],
    order: 'name',
  );

  /// أحاديث بلفظ من المتن (في المتن الجامع أو لفظ أحد الطرق).
  Future<List<Hadith>> searchByMatn(String q) {
    final n = '%${normalizeArabic(q)}%';
    return _query(db.hadiths, 'search_matn LIKE ?', [n]);
  }

  Future<List<Isnad>> isnadsOf(String hadithId) =>
      _query(db.isnads, 'hadith_id = ?', [hadithId], order: 'created_at');

  Future<List<IsnadRoute>> routesOf(String hadithId) async => [
    for (final i in await isnadsOf(hadithId))
      IsnadRoute(i.id, decodeChain(i.chain), matn: i.matnText),
  ];

  Future<IsnadGraph> graphOf(String hadithId) async =>
      IsnadGraph(await routesOf(hadithId));

  /// كل الأسانيد التي يقع فيها الراوي (بهويته المحررة).
  Future<List<Isnad>> isnadsOfNarrator(String narratorId) => _query(
    db.isnads,
    'id IN (SELECT isnad_id FROM isnad_positions WHERE narrator_id = ?)',
    [narratorId],
  );

  Future<List<Hadith>> _hadithsWhereIsnad(
    String isnadWhere,
    List<Object> a,
  ) => _query(
    db.hadiths,
    'id IN (SELECT hadith_id FROM isnads WHERE $_visible AND ($isnadWhere))',
    [ownerId, ...a],
  );

  Future<List<Hadith>> hadithsOfNarrator(String narratorId) =>
      _hadithsWhereIsnad(
        'id IN (SELECT isnad_id FROM isnad_positions WHERE narrator_id = ?)',
        [narratorId],
      );

  /// أحاديث الصحابي: الراوي في آخر موضع من الإسناد.
  Future<List<Hadith>> hadithsOfSahabi(String narratorId) => _hadithsWhereIsnad(
    'id IN (SELECT p.isnad_id FROM isnad_positions p WHERE p.narrator_id = ? '
    'AND p.position = (SELECT max(q.position) FROM isnad_positions q '
    'WHERE q.isnad_id = p.isnad_id))',
    [narratorId],
  );

  /// أحاديث يروي فيها [studentId] عن [shaykhId] مباشرة.
  Future<List<Hadith>> hadithsOfPair(
    String studentId,
    String shaykhId,
  ) => _hadithsWhereIsnad(
    'id IN (SELECT s.isnad_id FROM isnad_positions s JOIN isnad_positions t '
    'ON t.isnad_id = s.isnad_id AND t.position = s.position + 1 '
    'WHERE s.narrator_id = ? AND t.narrator_id = ?)',
    [studentId, shaykhId],
  );

  Future<List<Hadith>> hadithsOfSource(String sourceId) =>
      _hadithsWhereIsnad('source_id = ?', [sourceId]);

  /// أحاديث حُرر لها هذا الراوي مدارًا.
  Future<List<Hadith>> hadithsOfMadar(String narratorId) => _query(
    db.hadiths,
    'id IN (SELECT hadith_id FROM madars WHERE $_visible AND narrator_id = ?)',
    [ownerId, narratorId],
  );

  /// الرواة المشتركون بين كل الأسانيد المعطاة.
  Future<List<Narrator>> sharedNarratorsOf(Set<String> isnadIds) {
    if (isnadIds.isEmpty) return Future.value(const []);
    final marks = List.filled(isnadIds.length, '?').join(',');
    return _query(
      db.narrators,
      'id IN (SELECT narrator_id FROM isnad_positions WHERE isnad_id IN ($marks) '
      'AND narrator_id IS NOT NULL GROUP BY narrator_id '
      'HAVING count(DISTINCT isnad_id) = ${isnadIds.length})',
      [...isnadIds],
      order: 'name',
    );
  }

  /// شيوخ الراوي وتلاميذه كما تظهر في الأسانيد المحفوظة (ربط محرر فقط).
  Future<({List<Narrator> shaykhs, List<Narrator> students})> linksOf(
    String narratorId,
  ) async {
    Future<List<Narrator>> near(int delta) => _query(
      db.narrators,
      'id IN (SELECT o.narrator_id FROM isnad_positions p JOIN isnad_positions o '
      'ON o.isnad_id = p.isnad_id AND o.position = p.position + $delta '
      'WHERE p.narrator_id = ? AND o.narrator_id IS NOT NULL)',
      [narratorId],
      order: 'name',
    );
    return (shaykhs: await near(1), students: await near(-1));
  }

  Future<List<Madar>> madarsOf(String hadithId) =>
      _query(db.madars, 'hadith_id = ?', [hadithId], order: 'created_at');

  Future<List<HadithRelation>> relationsOf(String hadithId) => _query(
    db.hadithRelations,
    'hadith_id = ? OR related_hadith_id = ?',
    [hadithId, hadithId],
  );

  Future<List<ScholarlyRevision>> revisionsOf(String entity, String rowId) =>
      (db.select(db.scholarlyRevisions)
            ..where((r) => r.entity.equals(entity) & r.rowId.equals(rowId))
            ..orderBy([(r) => OrderingTerm.asc(r.createdAt)]))
          .get();

  // --------------------------------------------------------------- كتابة
  static String _req(String? v, String field, {int max = 20000}) {
    final t = v?.trim() ?? '';
    if (t.isEmpty || t.length > max) {
      throw ArgumentError.value(v, field, 'required, 1..$max chars');
    }
    return t;
  }

  static String? _opt(String? v) {
    final t = v?.trim();
    return t == null || t.isEmpty ? null : t;
  }

  Future<void> _log(
    String entity,
    String rowId,
    String action, {
    String? note,
    String? sourceId,
  }) async {
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.scholarlyRevisions)
        .insertReturning(
          ScholarlyRevisionsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            entity: entity,
            rowId: rowId,
            action: action,
            note: Value(_opt(note)),
            sourceId: Value(sourceId),
          ),
        );
    await recordChange(
      SyncEntity.scholarlyRevisions,
      row,
      rowId: id,
      deleted: false,
    );
  }

  Future<T> _created<T extends DataClass>(
    String entity,
    String id,
    T row, {
    String? sourceId,
  }) async {
    await recordChange(entity, row, rowId: id, deleted: false);
    await _log(entity, id, 'create', sourceId: sourceId);
    return row;
  }

  Future<void> _requireVisible(TableInfo t, String id, String what) async {
    final n = await db
        .customSelect(
          'SELECT 1 FROM ${t.actualTableName} WHERE id = ? AND $_visible',
          variables: [Variable.withString(id), Variable.withString(ownerId)],
        )
        .get();
    if (n.isEmpty) throw StateError('unknown $what: $id');
  }

  Future<ScholarlySource> addSource({
    required String title,
    String? author,
    String? edition,
    String? publisher,
  }) => db.transaction(() async {
    final t = stamp();
    final id = newUuidV4();
    final ti = _req(title, 'title', max: 300);
    final row = await db
        .into(db.scholarlySources)
        .insertReturning(
          ScholarlySourcesCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            title: ti,
            author: Value(_opt(author)),
            edition: Value(_opt(edition)),
            publisher: Value(_opt(publisher)),
            searchText: normalizeArabic('$ti ${author ?? ''}'),
          ),
        );
    return _created(SyncEntity.scholarlySources, id, row);
  });

  /// راوٍ جديد. الترجمة لا تُحفظ دون مصدرها.
  Future<Narrator> addNarrator({
    required String name,
    String? kunya,
    String? nisba,
    int? tabaqa,
    int? deathAh,
    String? bio,
    Citation? bioSource,
  }) => db.transaction(() async {
    final n = _req(name, 'name', max: 200);
    if (_opt(bio) != null && bioSource == null) {
      throw ArgumentError.value(bio, 'bio', 'a biography needs its source');
    }
    if (bioSource != null) {
      await _requireVisible(db.scholarlySources, bioSource.sourceId, 'source');
    }
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.narrators)
        .insertReturning(
          NarratorsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            name: n,
            kunya: Value(_opt(kunya)),
            nisba: Value(_opt(nisba)),
            tabaqa: Value(tabaqa),
            deathAh: Value(deathAh),
            bio: Value(_opt(bio)),
            sourceId: Value(bioSource?.sourceId),
            volume: Value(bioSource?.volume),
            page: Value(bioSource?.page),
            searchName: normalizeArabic('$n ${kunya ?? ''} ${nisba ?? ''}'),
          ),
        );
    return _created(
      SyncEntity.narrators,
      id,
      row,
      sourceId: bioSource?.sourceId,
    );
  });

  Future<Hadith> addHadith({required String title, required String matn}) =>
      db.transaction(() async {
        final t = stamp();
        final id = newUuidV4();
        final m = _req(matn, 'matn');
        final row = await db
            .into(db.hadiths)
            .insertReturning(
              HadithsCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: t,
                updatedAt: t,
                title: _req(title, 'title', max: 200),
                matn: m,
                searchMatn: normalizeArabic(m),
              ),
            );
        return _created(SyncEntity.hadiths, id, row);
      });

  Future<void> _checkChain(List<ChainLink> chain) async {
    if (chain.isEmpty) throw ArgumentError.value(chain, 'chain', 'empty');
    for (final l in chain) {
      if (l.name.trim().isEmpty) throw ArgumentError('chain link without name');
      if (l.narratorId != null) {
        await _requireVisible(db.narrators, l.narratorId!, 'narrator');
      }
    }
  }

  /// طريق من مصدر: [rawText] كما في المصدر حرفًا بحرف، و[chain] حلقاته.
  Future<Isnad> addIsnad({
    required String hadithId,
    required Citation citation,
    required String rawText,
    required List<ChainLink> chain,
    String? matnText,
    String provenance = Provenance.transmitted,
  }) => db.transaction(() async {
    await _requireVisible(db.hadiths, hadithId, 'hadith');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    await _checkChain(chain);
    if (rawText.trim().isEmpty) throw ArgumentError.value(rawText, 'rawText');
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.isnads)
        .insertReturning(
          IsnadsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            hadithId: hadithId,
            sourceId: citation.sourceId,
            volume: Value(citation.volume),
            page: Value(citation.page),
            number: Value(citation.number),
            rawText: rawText, // كما ورد، دون تشذيب.
            matnText: Value(_opt(matnText)),
            chain: encodeChain(chain),
            provenance: Value(provenance),
          ),
        );
    await IsnadSync.rebuildPositions(db, row);
    if (_opt(matnText) != null) await _extendMatnSearch(hadithId, matnText!);
    return _created(SyncEntity.isnads, id, row, sourceId: citation.sourceId);
  });

  // لفظ الطريق يدخل في بحث المتن للحديث إن كان الحديث للمستخدم.
  Future<void> _extendMatnSearch(String hadithId, String matn) async {
    await _edit(
      db.hadiths,
      SyncEntity.hadiths,
      hadithId,
      'search_matn = search_matn || ? ',
      [' ${normalizeArabic(matn)}'],
      log: false,
      keepStatus: true,
      quiet: true,
    );
  }

  /// يعدّل سجلًا للمستخدم غير معتمد. التعديل يعيده مسودة، فيُرسل للمراجعة
  /// من جديد. يرمي [StateError] لغير ذلك.
  Future<T?> _edit<T extends DataClass>(
    TableInfo<Table, T> t,
    String entity,
    String id,
    String set,
    List<Object?> args, {
    String action = 'update',
    String? note,
    bool log = true,
    bool keepStatus = false,
    bool quiet = false,
    String allowed = "'draft', 'in_review', 'rejected'",
  }) async {
    final rows = await db.customWriteReturning(
      'UPDATE ${t.actualTableName} SET $set, '
      '${keepStatus ? '' : "status = 'draft', "}'
      'updated_at = ?, version = version + 1 '
      'WHERE id = ? AND owner_id = ? AND deleted_at IS NULL '
      'AND status IN ($allowed) RETURNING *',
      variables: [
        for (final a in args) Variable(a),
        Variable(stamp()),
        Variable.withString(id),
        Variable.withString(ownerId),
      ],
      updates: {t},
    );
    if (rows.isEmpty) {
      if (quiet) return null;
      throw StateError('$entity $id is not an editable record of this user');
    }
    final row = await t.map(rows.single.data);
    await recordChange(entity, row, rowId: id, deleted: false);
    if (log) await _log(entity, id, action, note: note);
    return row;
  }

  Future<Narrator> updateNarrator(
    String id, {
    required String name,
    String? kunya,
    String? nisba,
    int? tabaqa,
    int? deathAh,
    String? bio,
    Citation? bioSource,
    String? note,
  }) => db.transaction(() async {
    final n = _req(name, 'name', max: 200);
    if (_opt(bio) != null && bioSource == null) {
      throw ArgumentError.value(bio, 'bio', 'a biography needs its source');
    }
    return (await _edit(
      db.narrators,
      SyncEntity.narrators,
      id,
      'name = ?, kunya = ?, nisba = ?, tabaqa = ?, death_ah = ?, bio = ?, '
      'source_id = ?, volume = ?, page = ?, search_name = ?',
      [
        n,
        _opt(kunya),
        _opt(nisba),
        tabaqa,
        deathAh,
        _opt(bio),
        bioSource?.sourceId,
        bioSource?.volume,
        bioSource?.page,
        normalizeArabic('$n ${kunya ?? ''} ${nisba ?? ''}'),
      ],
      note: note,
    ))!;
  });

  /// تحرير حلقات إسناد (ربط الأسماء بالرواة أو تصحيح التقسيم). نص الإسناد
  /// الأصلي لا يتغير، ويصير مصدر السلسلة تحريرًا علميًا.
  Future<Isnad> updateChain(
    String isnadId,
    List<ChainLink> chain, {
    String? note,
  }) => db.transaction(() async {
    await _checkChain(chain);
    final row = (await _edit(
      db.isnads,
      SyncEntity.isnads,
      isnadId,
      'chain = ?, provenance = ?',
      [encodeChain(chain), Provenance.editorial],
      action: 'edit_chain',
      note: note,
    ))!;
    await IsnadSync.rebuildPositions(db, row);
    return row;
  });

  /// مدار موثق: الراوي يقع في طرق الحديث، مع وجه الاختيار ومصدره.
  Future<Madar> addMadar({
    required String hadithId,
    required String narratorId,
    required String rationale,
    required Citation citation,
    String? criticQuote,
  }) => db.transaction(() async {
    await _requireVisible(db.hadiths, hadithId, 'hadith');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    final inRoutes = await db
        .customSelect(
          'SELECT 1 FROM isnad_positions p JOIN isnads i ON i.id = p.isnad_id '
          'WHERE i.hadith_id = ? AND p.narrator_id = ? LIMIT 1',
          variables: [
            Variable.withString(hadithId),
            Variable.withString(narratorId),
          ],
        )
        .get();
    if (inRoutes.isEmpty) {
      throw StateError(
        'the madar must be a linked narrator in this hadith\'s routes',
      );
    }
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.madars)
        .insertReturning(
          MadarsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            hadithId: hadithId,
            narratorId: narratorId,
            rationale: _req(rationale, 'rationale', max: 5000),
            criticQuote: Value(_opt(criticQuote)),
            sourceId: citation.sourceId,
            volume: Value(citation.volume),
            page: Value(citation.page),
          ),
        );
    return _created(SyncEntity.madars, id, row, sourceId: citation.sourceId);
  });

  /// متابعة أو شاهد بين حديثين، بتحرير موثق.
  /// يسجل أن السجل جاء من ملف استيراد، باسم الملف أو وصفه، في سجل المراجعات.
  Future<void> logImport(String entity, String rowId, String? label) =>
      _log(entity, rowId, 'import', note: _opt(label));

  /// قول ناقد في راوٍ أو في طريق، بنصه وموضعه. نقل لا حكم: لا يغيّر شيئًا
  /// في الراوي ولا في الحديث.
  Future<CriticStatement> addCriticStatement({
    String? narratorId,
    String? isnadId,
    required String critic,
    required String statement,
    required Citation citation,
  }) => db.transaction(() async {
    if ((narratorId == null) == (isnadId == null)) {
      throw ArgumentError('a statement is about one narrator or one route');
    }
    if (narratorId != null) {
      await _requireVisible(db.narrators, narratorId, 'narrator');
    }
    if (isnadId != null) await _requireVisible(db.isnads, isnadId, 'isnad');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.criticStatements)
        .insertReturning(
          CriticStatementsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            narratorId: Value(narratorId),
            isnadId: Value(isnadId),
            critic: _req(critic, 'critic', max: 200),
            statement: _req(statement, 'statement', max: 5000),
            sourceId: citation.sourceId,
            volume: Value(citation.volume),
            page: Value(citation.page),
            number: Value(citation.number),
          ),
        );
    return _created(
      SyncEntity.criticStatements,
      id,
      row,
      sourceId: citation.sourceId,
    );
  });

  /// شيخ وتلميذ بنص كتاب من كتب الرجال، بعزو.
  Future<NarratorLink> addNarratorLink({
    required String shaykhId,
    required String studentId,
    required Citation citation,
    String? note,
  }) => db.transaction(() async {
    if (shaykhId == studentId) {
      throw ArgumentError('a narrator is not their own shaykh');
    }
    await _requireVisible(db.narrators, shaykhId, 'narrator');
    await _requireVisible(db.narrators, studentId, 'narrator');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.narratorLinks)
        .insertReturning(
          NarratorLinksCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            shaykhId: shaykhId,
            studentId: studentId,
            note: Value(_opt(note)),
            sourceId: citation.sourceId,
            volume: Value(citation.volume),
            page: Value(citation.page),
          ),
        );
    return _created(
      SyncEntity.narratorLinks,
      id,
      row,
      sourceId: citation.sourceId,
    );
  });

  /// حديث متعلق بآية بنص مصدر (تفسير أو تخريج)، بعزو.
  Future<AyahHadithLink> addAyahHadithLink({
    required String ayahKey,
    required String hadithId,
    required Citation citation,
    String? note,
  }) => db.transaction(() async {
    if (!isValidAyahKey(ayahKey)) {
      throw ArgumentError.value(ayahKey, 'ayahKey', 'no such surah:ayah');
    }
    await _requireVisible(db.hadiths, hadithId, 'hadith');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.ayahHadithLinks)
        .insertReturning(
          AyahHadithLinksCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            ayahKey: ayahKey,
            hadithId: hadithId,
            note: Value(_opt(note)),
            sourceId: citation.sourceId,
            volume: Value(citation.volume),
            page: Value(citation.page),
          ),
        );
    return _created(
      SyncEntity.ayahHadithLinks,
      id,
      row,
      sourceId: citation.sourceId,
    );
  });

  /// الأحاديث المربوطة بآية بعزو، مع الربط نفسه (مصدره وموضعه وحالته).
  Future<List<({AyahHadithLink link, Hadith hadith})>> hadithsOfAyah(
    String ayahKey,
  ) async {
    final links =
        await (db.select(db.ayahHadithLinks)
              ..where(
                (l) =>
                    l.ayahKey.equals(ayahKey) &
                    l.deletedAt.isNull() &
                    (l.ownerId.equals(ownerId) | l.status.equals('approved')),
              )
              ..orderBy([(l) => OrderingTerm.asc(l.createdAt)]))
            .get();
    return [
      for (final l in links)
        if (await hadith(l.hadithId) case final h?) (link: l, hadith: h),
    ];
  }

  /// أقوال النقاد في راوٍ، بالأحدث أولًا.
  Future<List<CriticStatement>> criticStatementsOf(String narratorId) =>
      (db.select(db.criticStatements)
            ..where(
              (c) =>
                  c.narratorId.equals(narratorId) &
                  c.deletedAt.isNull() &
                  (c.ownerId.equals(ownerId) | c.status.equals('approved')),
            )
            ..orderBy([(c) => OrderingTerm.desc(c.createdAt)]))
          .get();

  Future<HadithRelation> addRelation({
    required String hadithId,
    required String relatedHadithId,
    required String kind,
    required Citation citation,
    String? note,
  }) => db.transaction(() async {
    if (kind != 'mutabaa' && kind != 'shahid') {
      throw ArgumentError.value(kind, 'kind');
    }
    await _requireVisible(db.hadiths, hadithId, 'hadith');
    await _requireVisible(db.hadiths, relatedHadithId, 'hadith');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.hadithRelations)
        .insertReturning(
          HadithRelationsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            hadithId: hadithId,
            relatedHadithId: relatedHadithId,
            kind: kind,
            note: Value(_opt(note)),
            sourceId: Value(citation.sourceId),
          ),
        );
    return _created(
      SyncEntity.hadithRelations,
      id,
      row,
      sourceId: citation.sourceId,
    );
  });

  /// دمج راويين ثبت علميًا أنهما واحد: يشترط بيانًا ومصدرًا، ويُسجل. يعيد
  /// ربط أسانيد المستخدم بالراوي الباقي. لا دمج آلي بتشابه الاسم.
  Future<void> mergeNarrator(
    String fromId,
    String intoId, {
    required String note,
    required Citation citation,
  }) => db.transaction(() async {
    if (fromId == intoId) {
      throw ArgumentError('cannot merge a narrator into itself');
    }
    _req(note, 'note', max: 5000);
    await _requireVisible(db.narrators, intoId, 'narrator');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    await _edit(
      db.narrators,
      SyncEntity.narrators,
      fromId,
      'merged_into = ?',
      [intoId],
      action: 'merge',
      note: note,
    );
    final mine = await (db.select(
      db.isnads,
    )..where((i) => i.ownerId.equals(ownerId) & i.deletedAt.isNull())).get();
    for (final i in mine) {
      final chain = decodeChain(i.chain);
      if (!chain.any((l) => l.narratorId == fromId)) continue;
      final relinked = [
        for (final l in chain) l.narratorId == fromId ? l.linkedTo(intoId) : l,
      ];
      final row = await _edit(
        db.isnads,
        SyncEntity.isnads,
        i.id,
        'chain = ?, provenance = ?',
        [encodeChain(relinked), Provenance.editorial],
        action: 'relink_after_merge',
        note: note,
        quiet: true,
      );
      if (row != null) await IsnadSync.rebuildPositions(db, row);
    }
  });

  TableInfo<Table, DataClass> _tableOf(String entity) => switch (entity) {
    SyncEntity.scholarlySources => db.scholarlySources,
    SyncEntity.narrators => db.narrators,
    SyncEntity.hadiths => db.hadiths,
    SyncEntity.isnads => db.isnads,
    SyncEntity.madars => db.madars,
    SyncEntity.hadithRelations => db.hadithRelations,
    SyncEntity.criticStatements => db.criticStatements,
    SyncEntity.narratorLinks => db.narratorLinks,
    SyncEntity.ayahHadithLinks => db.ayahHadithLinks,
    SyncEntity.fiqhIssues => db.fiqhIssues,
    SyncEntity.fiqhPositions => db.fiqhPositions,
    SyncEntity.fiqhEvidences => db.fiqhEvidences,
    SyncEntity.fiqhEditorialNotes => db.fiqhEditorialNotes,
    _ => throw ArgumentError.value(entity, 'entity'),
  } as TableInfo<Table, DataClass>;

  /// إرسال مسودة للمراجعة الشرعية.
  Future<void> submitForReview(String entity, String id, {String? note}) =>
      db.transaction(() async {
        await _edit(
          _tableOf(entity),
          entity,
          id,
          "status = 'in_review'",
          const [],
          action: 'submit',
          note: note,
          keepStatus: true,
          allowed: "'draft', 'rejected'",
        );
      });

  /// إرجاع ما أُرسل للمراجعة إلى مسودة قبل القرار.
  Future<void> returnToDraft(String entity, String id, {String? note}) =>
      db.transaction(() async {
        await _edit(
          _tableOf(entity),
          entity,
          id,
          "status = 'draft'",
          const [],
          action: 'return_to_draft',
          note: note,
          keepStatus: true,
          allowed: "'in_review'",
        );
      });

  /// حذف منطقي لسجل غير معتمد للمستخدم.
  Future<void> delete(String entity, String id, {String? note}) =>
      db.transaction(() async {
        final t = _tableOf(entity);
        final rows = await db.customWriteReturning(
          'UPDATE ${t.actualTableName} SET deleted_at = ?, updated_at = ?, '
          'version = version + 1 WHERE id = ? AND owner_id = ? '
          "AND deleted_at IS NULL AND status <> 'approved' RETURNING *",
          variables: [
            Variable(stamp()),
            Variable(stamp()),
            Variable.withString(id),
            Variable.withString(ownerId),
          ],
          updates: {t},
        );
        if (rows.isEmpty) throw StateError('$entity $id is not deletable');
        final row = await t.map(rows.single.data);
        if (row is Isnad) await IsnadSync.rebuildPositions(db, row);
        await recordChange(entity, row, rowId: id, deleted: true);
        await _log(entity, id, 'delete', note: note);
      });
}
