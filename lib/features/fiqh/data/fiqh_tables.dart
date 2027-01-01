import 'package:drift/drift.dart';

import '../../../core/database/user_data_tables.dart';

// موسوعة المسائل الفقهية (المخطط v6). كل جدول سجل قابل للمزامنة، بالحالة
// نفسها: draft → in_review → approved/rejected، و«معتمد» لا يُكتب على الجهاز.
// المصادر من scholarly_sources، والأحاديث من hadiths، وسجل التعديلات في
// scholarly_revisions (على الخادم يعرضه المنظور fiqh_revisions).
//
// طبقات التحرير منفصلة: النص المنقول (fiqh_positions.quoted_text)، والدليل
// المنقول (fiqh_evidences.text)، ووجه الاستدلال المنقول (istidlal)، ثم
// التحليل العلمي والترجيح (fiqh_editorial_notes) بقلم محرر، لا آليًا.

// قيود CHECK حرفية: محلل Drift لا يقرأ الثوابت ولا الدوال (لقطة المخطط).

/// مسألة فقهية: عنوانها ووصفها وبابها. لا حكم فيها؛ الأقوال في fiqh_positions.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS fiqh_issues_chapter ON fiqh_issues (chapter)',
)
class FiqhIssues extends Table with SyncedRecord {
  TextColumn get title => text().withLength(min: 1, max: 300)();
  TextColumn get description => text().nullable()();

  /// الباب الفقهي بمفتاح ثابت (taharah، salah…)؛ التسمية في الترجمة.
  TextColumn get chapter => text().withLength(min: 1, max: 60)();
  TextColumn get topic => text().nullable()();
  TextColumn get classification => text().nullable()();

  /// كلمات مفتاحية مفصولة بفواصل، كما أدخلها المحرر.
  TextColumn get keywords => text().nullable()();

  /// النص المطبّع للبحث (العنوان والوصف والكلمات)، لا يُعرض.
  TextColumn get searchText => text()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
  ];
}

/// قول في مسألة: لمذهب أو لعالم، بنصه المنقول حرفيًا ومصدره وموضعه.
/// [school] مفتاح حر (hanafi، maliki، shafii، hanbali، أو غيره) أو null
/// لعالم خارج المذاهب. [internalNote] للرواية أو الوجه داخل المذهب، فلا
/// يُفترض اتفاق المذهب على قول واحد.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS fiqh_positions_issue ON fiqh_positions (issue_id)',
)
class FiqhPositions extends Table with SyncedRecord {
  TextColumn get issueId => text()();
  TextColumn get school => text().nullable()();
  TextColumn get scholar => text().nullable()();
  TextColumn get position => text().withLength(min: 1, max: 2000)();
  TextColumn get quotedText => text().withLength(min: 1, max: 20000)();
  TextColumn get internalNote => text().nullable()();
  TextColumn get sourceId => text()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get searchText => text()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    // مذهب أو عالم: لا قول بلا قائل.
    'CHECK (school IS NOT NULL OR scholar IS NOT NULL)',
    "CHECK (school IS NULL OR (school NOT GLOB '*[^a-z_]*' AND length(school) BETWEEN 2 AND 40))",
  ];
}

/// دليل في مسألة، لقول بعينه أو للمسألة عامة، بنصه المنقول ومصدره.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS fiqh_evidences_issue ON fiqh_evidences (issue_id, position_id)',
)
class FiqhEvidences extends Table with SyncedRecord {
  TextColumn get issueId => text()();
  TextColumn get positionId => text().nullable()();
  TextColumn get kind => text()();
  TextColumn get ayahKey => text().nullable()();
  TextColumn get hadithId => text().nullable()();

  /// الدليل كما نقله المصدر (نص الإجماع أو القياس أو الإحالة).
  TextColumn get evidenceText => text().withLength(min: 1, max: 20000)();
  TextColumn get sourceId => text()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get takhrijSourceId => text().nullable()();
  TextColumn get takhrijVolume => text().nullable()();
  TextColumn get takhrijPage => text().nullable()();

  /// وجه الاستدلال كما نقله المصدر نفسه.
  TextColumn get istidlal => text().nullable()();

  /// ملاحظة علمية للمحرر، تظهر موسومة بأنها تحرير.
  TextColumn get notes => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    "CHECK (kind IN ('quran', 'hadith', 'ijma', 'qiyas', 'other'))",
    "CHECK (kind <> 'quran' OR ayah_key IS NOT NULL)",
    "CHECK (kind <> 'hadith' OR hadith_id IS NOT NULL)",
    // قيد «السورة:الآية» نفسه في ayah_hadith_links (v5).
    "CHECK (ayah_key IS NULL OR ((ayah_key GLOB '[1-9]:[1-9]' OR ayah_key GLOB '[1-9]:[1-9][0-9]' OR ayah_key GLOB '[1-9]:[1-9][0-9][0-9]' OR ayah_key GLOB '[1-9][0-9]:[1-9]' OR ayah_key GLOB '[1-9][0-9]:[1-9][0-9]' OR ayah_key GLOB '[1-9][0-9]:[1-9][0-9][0-9]' OR ayah_key GLOB '[1-9][0-9][0-9]:[1-9]' OR ayah_key GLOB '[1-9][0-9][0-9]:[1-9][0-9]' OR ayah_key GLOB '[1-9][0-9][0-9]:[1-9][0-9][0-9]') AND CAST(substr(ayah_key, 1, instr(ayah_key, ':') - 1) AS INTEGER) BETWEEN 1 AND 114 AND CAST(substr(ayah_key, instr(ayah_key, ':') + 1) AS INTEGER) BETWEEN 1 AND 286))",
    'CHECK (takhrij_source_id IS NOT NULL OR (takhrij_volume IS NULL AND takhrij_page IS NULL))',
  ];
}

/// التحليل العلمي والترجيح: تحرير بشري موسوم، لا يصدر آليًا. الترجيح لا
/// يُعرض إلا معتمدًا.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS fiqh_editorial_notes_issue ON fiqh_editorial_notes (issue_id)',
)
class FiqhEditorialNotes extends Table with SyncedRecord {
  TextColumn get issueId => text()();
  TextColumn get kind => text()();
  TextColumn get body => text().withLength(min: 1, max: 20000)();
  TextColumn get sourceId => text().nullable()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    "CHECK (kind IN ('analysis', 'tarjih'))",
  ];
}
