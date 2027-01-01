import 'package:drift/drift.dart';

/// حقول مشتركة لكل سجل مستخدم قابل للمزامنة (docs/DATABASE.md §1،
/// docs/ARCHITECTURE.md §8).
///
/// - [id]: UUID يُولَّد على الجهاز، فلا يتعارض سجلان من جهازين.
/// - [ownerId]: صاحب السجل (الضيف المحلي أو حساب). كل استعلام يُقيَّد به.
/// - [version]: يزيد مع كل تعديل؛ يُقارن قبل [updatedAt] عند التعارض كي لا
///   تحسم ساعة جهاز مضبوطة خطأً التعارض.
/// - [deletedAt]: حذف منطقي؛ لا يُحذف سجل مستخدم حذفًا فعليًا.
mixin SyncedRecord on Table {
  TextColumn get id => text().withLength(min: 36, max: 36)();
  TextColumn get ownerId => text().withLength(min: 1, max: 128)();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// أنواع المراجع المسموح بها في العلامات والمفضلة والملاحظات. تُكتب نصًا
// حرفيًا في كل جدول لأن drift_dev يقرأ القيود نصوصًا ثابتة عند التوليد.

/// علامات المستخدم: مرجع واحد حي لكل مستخدم ونوع ومفتاح.
@TableIndex.sql(
  'CREATE UNIQUE INDEX IF NOT EXISTS bookmarks_owner_ref ON bookmarks '
  '(owner_id, ref_type, ref_key) WHERE deleted_at IS NULL',
)
class Bookmarks extends Table with SyncedRecord {
  TextColumn get refType => text()();
  TextColumn get refKey => text().withLength(min: 1, max: 200)();

  @override
  List<String> get customConstraints => [
    "CHECK (ref_type IN ('ayah', 'hadith', 'dhikr', 'book_page'))",
  ];
}

/// المفضلة: البنية نفسها، منفصلة عن العلامات في الاستعمال.
@TableIndex.sql(
  'CREATE UNIQUE INDEX IF NOT EXISTS favorites_owner_ref ON favorites '
  '(owner_id, ref_type, ref_key) WHERE deleted_at IS NULL',
)
class Favorites extends Table with SyncedRecord {
  TextColumn get refType => text()();
  TextColumn get refKey => text().withLength(min: 1, max: 200)();

  @override
  List<String> get customConstraints => [
    // v6: مسائل الموسوعة الفقهية في المفضلة (الجدول يُعاد بناؤه بنقل صفوفه).
    "CHECK (ref_type IN ('ayah', 'hadith', 'dhikr', 'book_page', 'fiqh_issue'))",
  ];
}

/// ملاحظات خاصة على مرجع. [conflictOf] يشير إلى الملاحظة الأصل حين تُحفظ
/// نسخة ثانية عند تعارض المزامنة، فلا يضيع نص المستخدم.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS notes_owner_ref ON notes (owner_id, ref_type, ref_key)',
)
class Notes extends Table with SyncedRecord {
  TextColumn get refType => text()();
  TextColumn get refKey => text().withLength(min: 1, max: 200)();
  TextColumn get body => text().withLength(min: 1, max: 20000)();
  TextColumn get conflictOf => text().nullable()();

  @override
  List<String> get customConstraints => [
    "CHECK (ref_type IN ('ayah', 'hadith', 'dhikr', 'book_page'))",
  ];
}

/// آخر موضع قراءة لكل نطاق محتوى (مثل `quran`) ولكل مستخدم.
@TableIndex.sql(
  'CREATE UNIQUE INDEX IF NOT EXISTS reading_positions_owner_scope ON reading_positions '
  '(owner_id, scope) WHERE deleted_at IS NULL',
)
class ReadingPositions extends Table with SyncedRecord {
  TextColumn get scope => text().withLength(min: 1, max: 40)();
  TextColumn get refKey => text().withLength(min: 1, max: 200)();
}

/// خطط المستخدم (حفظ، قراءة، مراجعة). [payload] JSON بصيغة يحددها [kind]
/// ويتحقق منها مستهلكها؛ الجدول لا يفترض محتوى شرعيًا.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS user_plans_owner ON user_plans (owner_id, status)',
)
class UserPlans extends Table with SyncedRecord {
  TextColumn get kind => text().withLength(min: 1, max: 40)();
  TextColumn get title => text().withLength(min: 1, max: 200)();
  TextColumn get payload => text()();
  TextColumn get status => text()();

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('active', 'paused', 'done'))",
    // كائن JSON فقط، مثل القيد السحابي (jsonb_typeof = 'object').
    "CHECK (json_valid(payload) AND json_type(payload) = 'object')",
  ];
}

/// سجل التغييرات المحلية بانتظار الدفع إلى الخادم. يُكتب في معاملة التغيير
/// نفسها، فلا يوجد تغيير بلا سجل ولا سجل بلا تغيير.
@TableIndex.sql(
  'CREATE INDEX IF NOT EXISTS sync_outbox_due ON sync_outbox (next_attempt_at, id)',
)
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get entity => text()();
  TextColumn get rowId => text()();
  TextColumn get ownerId => text()();
  TextColumn get op => text()();
  TextColumn get payload => text()();
  DateTimeColumn get createdAt => dateTime()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();

  @override
  List<String> get customConstraints => [
    "CHECK (op IN ('upsert', 'delete'))",
    'CHECK (attempts >= 0)',
    'CHECK (json_valid(payload))',
  ];
}
