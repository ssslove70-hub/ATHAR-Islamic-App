import 'package:drift/drift.dart';

import '../../../core/database/user_data_tables.dart';

// شجرة الأسانيد ومداراتها (المخطط v3). كل جدول سجل قابل للمزامنة
// (SyncedRecord): صاحبه من أدخله، ويُدفع عبر sync_outbox.
//
// الحالة (`status`): draft → in_review → approved/rejected. «معتمد» لا يُكتب
// على الجهاز؛ يأتي من الخادم بعد قرار sharia_approver (PR #8).
// المصدر (`provenance`): transmitted = منقول من مصدر كما هو،
// automated = استخراج آلي مقترح، editorial = تحرير علمي.

/// مصدر علمي (كتاب). الجزء والصفحة ورقم الحديث على السجل الذي يعزو إليه.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS scholarly_sources_search ON scholarly_sources (search_text)',
)
class ScholarlySources extends Table with SyncedRecord {
  TextColumn get title => text().withLength(min: 1, max: 300)();
  TextColumn get author => text().nullable()();
  TextColumn get edition => text().nullable()();
  TextColumn get publisher => text().nullable()();
  TextColumn get searchText => text()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
  ];
}

/// راوٍ: هوية علمية محررة. لا يُنشأ ولا يُدمج راويان بتشابه الاسم؛ ربط اسم
/// في إسناد براوٍ قرار تحريري موثق (`isnad_positions.narrator_id`).
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS narrators_search ON narrators (search_name)',
)
class Narrators extends Table with SyncedRecord {
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get kunya => text().nullable()();
  TextColumn get nisba => text().nullable()();

  /// الطبقة كما يحددها المصدر الرجالي (مثل طبقات التقريب).
  IntColumn get tabaqa => integer().nullable()();
  IntColumn get deathAh => integer().nullable()();

  /// الترجمة كما في المصدر، مع عزوها.
  TextColumn get bio => text().nullable()();
  TextColumn get sourceId => text().nullable()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get searchName => text()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  /// عند الدمج: الراوي الذي دُمج فيه هذا السجل.
  TextColumn get mergedInto => text().nullable()();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    'CHECK (tabaqa IS NULL OR tabaqa BETWEEN 1 AND 20)',
    'CHECK (death_ah IS NULL OR death_ah BETWEEN 1 AND 1500)',
  ];
}

/// حديث: المتن كما ورد، وتُعلَّق عليه طرقه.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS hadiths_search ON hadiths (search_matn)',
)
class Hadiths extends Table with SyncedRecord {
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get matn => text().withLength(min: 1, max: 20000)();
  TextColumn get searchMatn => text()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
  ];
}

/// طريق (إسناد) من مصدر معيّن. [rawText] نص الإسناد كما في المصدر حرفًا
/// بحرف، و[chain] الرواة مرتبين: الموضع 1 شيخ المصنف، والأخير الصحابي.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS isnads_hadith ON isnads (hadith_id)',
)
class Isnads extends Table with SyncedRecord {
  TextColumn get hadithId => text()();
  TextColumn get sourceId => text()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get number => text().nullable()();
  TextColumn get rawText => text().withLength(min: 1, max: 5000)();
  TextColumn get matnText => text().nullable()();

  /// مصفوفة JSON: `[{"name": …, "form": …, "narratorId": …|null}, …]`.
  TextColumn get chain => text()();
  TextColumn get provenance =>
      text().withDefault(const Constant('transmitted'))();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    "CHECK (provenance IN ('transmitted', 'automated', 'editorial'))",
    "CHECK (json_valid(chain) AND json_type(chain) = 'array')",
  ];
}

/// فهرس محلي يُبنى من [Isnads.chain] في معاملة الكتابة نفسها (لا يُزامَن):
/// للبحث والتنقل بين الرواة والأسانيد.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS isnad_positions_narrator ON isnad_positions (narrator_id)',
)
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS isnad_positions_name ON isnad_positions (name_norm)',
)
class IsnadPositions extends Table {
  TextColumn get isnadId => text()();
  IntColumn get position => integer()();
  TextColumn get ownerId => text()();
  TextColumn get narratorId => text().nullable()();
  TextColumn get nameAsWritten => text()();
  TextColumn get nameNorm => text()();
  TextColumn get form => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {isnadId, position};

  @override
  List<String> get customConstraints => ['CHECK (position >= 1)'];
}

/// مدار الحديث: تحرير علمي موثق، لا يُنشأ آليًا. الاقتراح الآلي يُحسب عند
/// العرض ولا يُخزن.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS madars_hadith ON madars (hadith_id)',
)
class Madars extends Table with SyncedRecord {
  TextColumn get hadithId => text()();
  TextColumn get narratorId => text()();

  /// وجه اختيار المدار.
  TextColumn get rationale => text().withLength(min: 1, max: 5000)();

  /// نص قول الناقد كما في مصدره.
  TextColumn get criticQuote => text().nullable()();
  TextColumn get sourceId => text()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
  ];
}

/// متابعة أو شاهد يربط حديثًا بآخر، بعزو.
class HadithRelations extends Table with SyncedRecord {
  TextColumn get hadithId => text()();
  TextColumn get relatedHadithId => text()();
  TextColumn get kind => text()();
  TextColumn get note => text().nullable()();
  TextColumn get sourceId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (kind IN ('mutabaa', 'shahid'))",
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    'CHECK (hadith_id <> related_hadith_id)',
  ];
}

/// سجل التعديلات والمراجعات العلمية (إلحاقي).
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS scholarly_revisions_row ON scholarly_revisions (entity, row_id)',
)
class ScholarlyRevisions extends Table with SyncedRecord {
  TextColumn get entity => text()();
  TextColumn get rowId => text()();
  TextColumn get action => text()();
  TextColumn get note => text().nullable()();
  TextColumn get sourceId => text().nullable()();
}

/// قول ناقد في راوٍ أو في طريق، بنصه كما في مصدره وموضعه. نقل موثق، لا حكم
/// من التطبيق: لا يُستخرج منه درجة ولا يُجمع آليًا.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS critic_statements_target ON critic_statements (narrator_id, isnad_id)',
)
class CriticStatements extends Table with SyncedRecord {
  TextColumn get narratorId => text().nullable()();
  TextColumn get isnadId => text().nullable()();

  /// الناقد كما سُمي في المصدر.
  TextColumn get critic => text().withLength(min: 1, max: 200)();

  /// نص القول حرفًا بحرف.
  TextColumn get statement => text().withLength(min: 1, max: 5000)();
  TextColumn get sourceId => text()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get number => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    'CHECK ((narrator_id IS NULL) <> (isnad_id IS NULL))',
  ];
}

/// شيخ وتلميذ بنص كتب الرجال، بعزو. منفصل عمّا يُستنتج من الأسانيد: هذا
/// منقول موثق، وذاك تحليل عند العرض.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS narrator_links_pair ON narrator_links (shaykh_id, student_id)',
)
class NarratorLinks extends Table with SyncedRecord {
  TextColumn get shaykhId => text()();
  TextColumn get studentId => text()();
  TextColumn get note => text().nullable()();
  TextColumn get sourceId => text()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    'CHECK (shaykh_id <> student_id)',
  ];
}

/// آية وحديث متعلق بها بنص مصدر (تفسير أو تخريج)، بعزو. الربط نقل موثق، لا
/// استنتاج من تشابه الألفاظ. `ayah_key` بصيغة «السورة:الآية».
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS ayah_hadith_links_ayah ON ayah_hadith_links (ayah_key)',
)
class AyahHadithLinks extends Table with SyncedRecord {
  TextColumn get ayahKey => text().withLength(min: 3, max: 7)();
  TextColumn get hadithId => text()();
  TextColumn get note => text().nullable()();
  TextColumn get sourceId => text()();
  TextColumn get volume => text().nullable()();
  TextColumn get page => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('draft'))();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('draft', 'in_review', 'approved', 'rejected'))",
    // الصيغة نفسها في Dart (isValidAyahKey) وعلى الخادم: أرقام بلا صفر في
    // أولها، والسورة 1–114، والآية 1–286؛ وعدد آيات كل سورة في Dart والخادم.
    "CHECK ((ayah_key GLOB '[1-9]:[1-9]' OR ayah_key GLOB '[1-9]:[1-9][0-9]' OR ayah_key GLOB '[1-9]:[1-9][0-9][0-9]' OR ayah_key GLOB '[1-9][0-9]:[1-9]' OR ayah_key GLOB '[1-9][0-9]:[1-9][0-9]' OR ayah_key GLOB '[1-9][0-9]:[1-9][0-9][0-9]' OR ayah_key GLOB '[1-9][0-9][0-9]:[1-9]' OR ayah_key GLOB '[1-9][0-9][0-9]:[1-9][0-9]' OR ayah_key GLOB '[1-9][0-9][0-9]:[1-9][0-9][0-9]') "
        "AND CAST(substr(ayah_key, 1, instr(ayah_key, ':') - 1) AS INTEGER) BETWEEN 1 AND 114 "
        "AND CAST(substr(ayah_key, instr(ayah_key, ':') + 1) AS INTEGER) BETWEEN 1 AND 286)",
  ];
}
