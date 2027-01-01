part of '../../isnad/data/isnad_repository.dart';

/// المذاهب الأربعة بمفاتيحها. أي مفتاح آخر بالصيغة نفسها مقبول (مثل zahiri)
/// دون تعديل البنية؛ والعالم خارج المذاهب بلا مفتاح.
abstract final class FiqhSchool {
  static const hanafi = 'hanafi';
  static const maliki = 'maliki';
  static const shafii = 'shafii';
  static const hanbali = 'hanbali';
  static const four = [hanafi, maliki, shafii, hanbali];
  static final _key = RegExp(r'^[a-z_]{2,40}$');
  static bool valid(String key) => _key.hasMatch(key);
}

abstract final class EvidenceKind {
  static const quran = 'quran';
  static const hadith = 'hadith';
  static const ijma = 'ijma';
  static const qiyas = 'qiyas';
  static const other = 'other';
  static const all = [quran, hadith, ijma, qiyas, other];
}

abstract final class EditorialKind {
  static const analysis = 'analysis';
  static const tarjih = 'tarjih';
}

/// المسألة كاملة للعرض: أقوالها مفصولة، وأدلة كل قول، وطبقة التحرير.
class FiqhIssueView {
  FiqhIssueView({
    required this.issue,
    required this.positions,
    required this.evidences,
    required this.editorial,
    required this.sources,
    required this.hadiths,
  });

  final FiqhIssue issue;
  final List<FiqhPosition> positions;
  final List<FiqhEvidence> evidences;

  /// التحليل المرئي، والترجيح المعتمد فقط (لا يُعرض ترجيح غير معتمد).
  final List<FiqhEditorialNote> editorial;
  final Map<String, ScholarlySource> sources;
  final Map<String, Hadith> hadiths;

  List<FiqhEvidence> evidencesOf(String? positionId) => [
    for (final e in evidences)
      if (e.positionId == positionId) e,
  ];
}

/// كتابة الموسوعة وقراءتها. كل قول ودليل بمصدره، ولا ترجيح ولا حكم آلي:
/// المستودع يحفظ ما أدخله المحرر كما هو.
class FiqhRepository extends IsnadRepository {
  FiqhRepository(super.db, super.ownerId, {super.clock});

  static String _searchOf(Iterable<String?> parts) =>
      normalizeArabic([for (final p in parts) ?p].join(' '));

  // --------------------------------------------------------------- قراءة
  Future<FiqhIssue?> issue(String id) async =>
      (await _query(db.fiqhIssues, 'id = ?', [id])).firstOrNull;

  /// المسائل، في باب أو بالبحث في العنوان والوصف والكلمات المفتاحية.
  /// [limit] يقتطع في SQL بالترتيب نفسه، فلا تُحمَّل كل النتائج لعرض أولها.
  Future<List<FiqhIssue>> issues({
    String? chapter,
    String query = '',
    int? limit,
  }) => _query(
    db.fiqhIssues,
    chapter == null
        ? 'search_text LIKE ?'
        : 'chapter = ? AND search_text LIKE ?',
    [?chapter, '%${normalizeArabic(query)}%'],
    order: 'title',
    limit: limit,
  );

  /// الأبواب التي فيها مسائل ظاهرة للمستخدم، وعدد مسائل كل باب.
  /// تُعد في SQL بشرط الرؤية نفسه، دون تحميل المسائل.
  Future<Map<String, int>> chapters() async {
    final rows = await db
        .customSelect(
          'SELECT chapter, COUNT(*) AS n FROM fiqh_issues WHERE $_visible '
          'GROUP BY chapter',
          variables: [Variable.withString(ownerId)],
          readsFrom: {db.fiqhIssues},
        )
        .get();
    return {for (final r in rows) r.read<String>('chapter'): r.read<int>('n')};
  }

  /// البحث داخل الأقوال ونصوصها المنقولة.
  Future<List<FiqhPosition>> searchPositions(String q, {int? limit}) => _query(
    db.fiqhPositions,
    'search_text LIKE ?',
    ['%${normalizeArabic(q)}%'],
    limit: limit,
  );

  Future<FiqhIssueView?> issueView(String id) async {
    final i = await issue(id);
    if (i == null) return null;
    final positions = await _query(db.fiqhPositions, 'issue_id = ?', [
      id,
    ], order: 'school IS NULL, school, created_at');
    final evidences = await _query(db.fiqhEvidences, 'issue_id = ?', [
      id,
    ], order: 'created_at');
    final editorial = [
      for (final n in await _query(db.fiqhEditorialNotes, 'issue_id = ?', [
        id,
      ], order: 'kind, created_at'))
        if (n.kind != EditorialKind.tarjih ||
            n.status == ScholarlyStatus.approved)
          n,
    ];
    final sourceIds = {
      for (final p in positions) p.sourceId,
      for (final e in evidences) ...[e.sourceId, ?e.takhrijSourceId],
      for (final n in editorial) ?n.sourceId,
    };
    final sources = <String, ScholarlySource>{
      for (final s in sourceIds) s: ?await source(s),
    };
    final hadiths = <String, Hadith>{
      for (final h in {for (final e in evidences) ?e.hadithId})
        h: ?await hadith(h),
    };
    return FiqhIssueView(
      issue: i,
      positions: positions,
      evidences: evidences,
      editorial: editorial,
      sources: sources,
      hadiths: hadiths,
    );
  }

  /// ترجيحات المستخدم التي لم تُعتمد بعد: لا تظهر في عرض المسألة.
  Future<List<FiqhEditorialNote>> myPendingTarjih(String issueId) =>
      (db.select(db.fiqhEditorialNotes)..where(
            (n) =>
                n.issueId.equals(issueId) &
                n.ownerId.equals(ownerId) &
                n.kind.equals(EditorialKind.tarjih) &
                n.status.isNotValue(ScholarlyStatus.approved) &
                n.deletedAt.isNull(),
          ))
          .get();

  /// المسائل التي يُستدل فيها بآية أو بحديث.
  Future<List<FiqhIssue>> issuesCiting({String? ayahKey, String? hadithId}) =>
      _query(
        db.fiqhIssues,
        'id IN (SELECT issue_id FROM fiqh_evidences WHERE deleted_at IS NULL '
        "AND (owner_id = ? OR status = 'approved') "
        'AND (ayah_key = ? OR hadith_id = ?))',
        [ownerId, ayahKey ?? '', hadithId ?? ''],
        order: 'title',
      );

  // --------------------------------------------------------------- كتابة
  Future<FiqhIssue> addIssue({
    required String title,
    required String chapter,
    String? description,
    String? topic,
    String? classification,
    String? keywords,
  }) => db.transaction(() async {
    final t = stamp();
    final id = newUuidV4();
    final title0 = IsnadRepository._req(title, 'title', max: 300);
    final chapter0 = IsnadRepository._req(chapter, 'chapter', max: 60);
    final row = await db
        .into(db.fiqhIssues)
        .insertReturning(
          FiqhIssuesCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            title: title0,
            chapter: chapter0,
            description: Value(IsnadRepository._opt(description)),
            topic: Value(IsnadRepository._opt(topic)),
            classification: Value(IsnadRepository._opt(classification)),
            keywords: Value(IsnadRepository._opt(keywords)),
            searchText: _searchOf([title0, description, topic, keywords]),
          ),
        );
    return _created(SyncEntity.fiqhIssues, id, row);
  });

  /// تعديل مسودة مسألة (أو مردودة). المعتمد لا يُعدَّل على الجهاز.
  Future<FiqhIssue> updateIssue(
    String id, {
    required String title,
    required String chapter,
    String? description,
    String? topic,
    String? classification,
    String? keywords,
  }) => db.transaction(() async {
    final title0 = IsnadRepository._req(title, 'title', max: 300);
    return (await _edit(
      db.fiqhIssues,
      SyncEntity.fiqhIssues,
      id,
      'title = ?, chapter = ?, description = ?, topic = ?, '
      'classification = ?, keywords = ?, search_text = ?',
      [
        title0,
        IsnadRepository._req(chapter, 'chapter', max: 60),
        IsnadRepository._opt(description),
        IsnadRepository._opt(topic),
        IsnadRepository._opt(classification),
        IsnadRepository._opt(keywords),
        _searchOf([title0, description, topic, keywords]),
      ],
    ))!;
  });

  Future<FiqhPosition> addPosition({
    required String issueId,
    String? school,
    String? scholar,
    required String position,
    required String quotedText,
    required Citation citation,
    String? internalNote,
  }) => db.transaction(() async {
    final school0 = IsnadRepository._opt(school);
    final scholar0 = IsnadRepository._opt(scholar);
    if (school0 == null && scholar0 == null) {
      throw ArgumentError('a position names its school or its scholar');
    }
    if (school0 != null && !FiqhSchool.valid(school0)) {
      throw ArgumentError.value(school, 'school', 'a lowercase key');
    }
    await _requireVisible(db.fiqhIssues, issueId, 'issue');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    final t = stamp();
    final id = newUuidV4();
    final position0 = IsnadRepository._req(position, 'position', max: 2000);
    final quoted = IsnadRepository._req(quotedText, 'quotedText');
    final row = await db
        .into(db.fiqhPositions)
        .insertReturning(
          FiqhPositionsCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            issueId: issueId,
            school: Value(school0),
            scholar: Value(scholar0),
            position: position0,
            quotedText: quoted,
            internalNote: Value(IsnadRepository._opt(internalNote)),
            sourceId: citation.sourceId,
            volume: Value(citation.volume),
            page: Value(citation.page),
            searchText: _searchOf([position0, quoted, scholar0]),
          ),
        );
    return _created(
      SyncEntity.fiqhPositions,
      id,
      row,
      sourceId: citation.sourceId,
    );
  });

  Future<FiqhEvidence> addEvidence({
    required String issueId,
    String? positionId,
    required String kind,
    String? ayahKey,
    String? hadithId,
    required String text,
    required Citation citation,
    Citation? takhrij,
    String? istidlal,
    String? notes,
  }) => db.transaction(() async {
    if (!EvidenceKind.all.contains(kind)) {
      throw ArgumentError.value(kind, 'kind');
    }
    if (kind == EvidenceKind.quran && ayahKey == null) {
      throw ArgumentError('quran evidence names its ayah');
    }
    if (kind == EvidenceKind.hadith && hadithId == null) {
      throw ArgumentError('hadith evidence names its hadith');
    }
    if (ayahKey != null && !isValidAyahKey(ayahKey)) {
      throw ArgumentError.value(ayahKey, 'ayahKey', 'no such surah:ayah');
    }
    await _requireVisible(db.fiqhIssues, issueId, 'issue');
    if (positionId != null) {
      final p = (await _query(db.fiqhPositions, 'id = ?', [
        positionId,
      ])).firstOrNull;
      if (p == null || p.issueId != issueId) {
        throw StateError('the position is not in this issue');
      }
    }
    if (hadithId != null) await _requireVisible(db.hadiths, hadithId, 'hadith');
    await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    if (takhrij != null) {
      await _requireVisible(db.scholarlySources, takhrij.sourceId, 'source');
    }
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.fiqhEvidences)
        .insertReturning(
          FiqhEvidencesCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            issueId: issueId,
            positionId: Value(positionId),
            kind: kind,
            ayahKey: Value(ayahKey),
            hadithId: Value(hadithId),
            evidenceText: IsnadRepository._req(text, 'text'),
            sourceId: citation.sourceId,
            volume: Value(citation.volume),
            page: Value(citation.page),
            takhrijSourceId: Value(takhrij?.sourceId),
            takhrijVolume: Value(takhrij?.volume),
            takhrijPage: Value(takhrij?.page),
            istidlal: Value(IsnadRepository._opt(istidlal)),
            notes: Value(IsnadRepository._opt(notes)),
          ),
        );
    return _created(
      SyncEntity.fiqhEvidences,
      id,
      row,
      sourceId: citation.sourceId,
    );
  });

  /// تحليل علمي أو ترجيح بقلم المحرر، موسوم بأنه تحرير. الترجيح لا يظهر
  /// في عرض المسألة إلا بعد اعتماده.
  Future<FiqhEditorialNote> addEditorialNote({
    required String issueId,
    required String kind,
    required String body,
    Citation? citation,
  }) => db.transaction(() async {
    if (kind != EditorialKind.analysis && kind != EditorialKind.tarjih) {
      throw ArgumentError.value(kind, 'kind');
    }
    await _requireVisible(db.fiqhIssues, issueId, 'issue');
    if (citation != null) {
      await _requireVisible(db.scholarlySources, citation.sourceId, 'source');
    }
    final t = stamp();
    final id = newUuidV4();
    final row = await db
        .into(db.fiqhEditorialNotes)
        .insertReturning(
          FiqhEditorialNotesCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            issueId: issueId,
            kind: kind,
            body: IsnadRepository._req(body, 'body'),
            sourceId: Value(citation?.sourceId),
            volume: Value(citation?.volume),
            page: Value(citation?.page),
          ),
        );
    return _created(
      SyncEntity.fiqhEditorialNotes,
      id,
      row,
      sourceId: citation?.sourceId,
    );
  });
}
