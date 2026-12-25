import 'package:drift/drift.dart';

/// جلسات المسبحة. الجلسة النشطة هي التي لم تُغلق بعد (`ended_at IS NULL`)،
/// والفهرس الجزئي الفريد يضمن وجود جلسة نشطة واحدة على الأكثر.
///
/// لا يُخزَّن هنا أي متن ذكر من التطبيق: `dhikr_text` نص يدخله المستخدم،
/// و`dhikr_ref` محجوز لربط ذكر معتمد لاحقًا (المرحلة 6، له source_id).
@TableIndex.sql(
  'CREATE UNIQUE INDEX tasbeeh_sessions_single_active '
  'ON tasbeeh_sessions ((1)) WHERE ended_at IS NULL',
)
class TasbeehSessions extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// ذكر مخصص من إدخال المستخدم (حتى 200 حرف).
  TextColumn get dhikrText =>
      text().nullable().withLength(min: 1, max: 200)();

  /// مرجع ذكر معتمد من محتوى التطبيق (غير مستخدم حتى المرحلة 6).
  TextColumn get dhikrRef => text().nullable()();

  /// الهدف (1..99999) أو null لبلا هدف.
  IntColumn get target => integer().nullable()();

  IntColumn get count => integer().withDefault(const Constant(0))();

  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();

  @override
  List<String> get customConstraints => [
        'CHECK (target IS NULL OR target BETWEEN 1 AND 99999)',
        'CHECK (count >= 0)',
      ];
}

/// صافي العدّ لكل جلسة في كل يوم (بالمنطقة الزمنية المختارة في التطبيق)،
/// للإحصاءات اليومية حتى لو امتدت الجلسة عبر منتصف الليل.
class TasbeehDayCounts extends Table {
  IntColumn get sessionId =>
      integer().references(TasbeehSessions, #id, onDelete: KeyAction.cascade)();

  /// 'YYYY-MM-DD'.
  TextColumn get day => text().withLength(min: 10, max: 10)();

  IntColumn get count => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {sessionId, day};

  @override
  List<String> get customConstraints => ['CHECK (count >= 0)'];
}
