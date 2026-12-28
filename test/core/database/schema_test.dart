import 'package:athar/core/database/athar_database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../generated_migrations/schema.dart';
import '../../generated_migrations/schema_v1.dart' as v1;

/// لقطات المخطط في drift_schemas/athar_database/ تُولَّد بـ:
///   dart run drift_dev schema dump lib/core/database/athar_database.dart drift_schemas/athar_database/
///   dart run drift_dev schema generate --data-classes --companions drift_schemas/athar_database/ test/generated_migrations/
/// عند رفع schemaVersion تُضاف لقطة الإصدار الجديد واختبار ترقية من كل إصدار سابق.
void main() {
  late SchemaVerifier verifier;

  setUpAll(() => verifier = SchemaVerifier(GeneratedHelper()));

  test('آخر لقطة محفوظة تطابق schemaVersion الحالي', () async {
    final db = AtharDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(
      GeneratedHelper.versions.last,
      db.schemaVersion,
      reason: 'a schemaVersion bump needs a new schema dump',
    );
  });

  test('القاعدة المنشأة بالكود الحالي تطابق لقطة v1', () async {
    // قاعدة فارغة: ينشئها onCreate من تعريفات الكود الحالي، ثم تُقارَن باللقطة.
    final db = AtharDatabase(NativeDatabase.memory());
    await verifier.migrateAndValidate(db, 1);
    await db.close();
  });

  test('بيانات قاعدة v1 تبقى كما هي عند فتحها بالكود الحالي', () async {
    final schema = await verifier.schemaAt(1);
    final old = v1.DatabaseAtV1(schema.newConnection());
    // لقطات المخطط تخزّن التاريخ كما في SQLite: ثوانٍ منذ 1970 (الافتراضي في Drift).
    final t0 = DateTime.utc(2026, 12, 25, 9, 30).millisecondsSinceEpoch ~/ 1000;
    await old
        .into(old.tasbeehSessions)
        .insert(
          v1.TasbeehSessionsCompanion.insert(
            count: const Value(33),
            startedAt: t0,
            updatedAt: t0,
          ),
        );
    await old
        .into(old.userSettings)
        .insert(
          v1.UserSettingsCompanion.insert(
            key: 'tasbeeh.haptics',
            value: 'true',
          ),
        );
    await old.close();

    final db = AtharDatabase(schema.newConnection());
    // يقارن بنية الملف القديم بما تتوقعه تعريفات الكود الحالي.
    await db.validateDatabaseSchema();
    final sessions = await db.select(db.tasbeehSessions).get();
    expect(sessions.single.count, 33);
    final settings = await db.select(db.userSettings).get();
    expect(
      {for (final s in settings) s.key: s.value},
      {'tasbeeh.haptics': 'true'},
    );
    await db.close();
  });
}
