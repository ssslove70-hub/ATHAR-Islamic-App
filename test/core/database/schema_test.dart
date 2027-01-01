import 'package:athar/core/database/athar_database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../generated_migrations/schema.dart';
import '../../generated_migrations/schema_v1.dart' as v1;
import '../../generated_migrations/schema_v2.dart' as v2;
import '../../generated_migrations/schema_v3.dart' as v3;
import '../../generated_migrations/schema_v4.dart' as v4;
import '../../generated_migrations/schema_v5.dart' as v5;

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

  test('القاعدة المنشأة بالكود الحالي تطابق لقطة v6', () async {
    // قاعدة فارغة: ينشئها onCreate من تعريفات الكود الحالي، ثم تُقارَن باللقطة.
    final db = AtharDatabase(NativeDatabase.memory());
    await verifier.migrateAndValidate(db, 6);
    await db.close();
  });

  test('الترقية من v2 إلى v6 تطابق لقطة v6', () async {
    final schema = await verifier.schemaAt(2);
    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    await db.close();
  });

  test('الترقية من v1 إلى v6 تطابق لقطة v6', () async {
    final schema = await verifier.schemaAt(1);
    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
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

  test('الترقية من v1 تحفظ المسبحة وإعدادات الصلاة كما هي', () async {
    final schema = await verifier.schemaAt(1);
    final old = v1.DatabaseAtV1(schema.newConnection());
    final t0 = DateTime.utc(2026, 12, 25, 9, 30).millisecondsSinceEpoch ~/ 1000;
    await old
        .into(old.tasbeehSessions)
        .insert(
          v1.TasbeehSessionsCompanion.insert(
            count: const Value(99),
            target: const Value(100),
            startedAt: t0,
            updatedAt: t0,
          ),
        );
    final session = await old.select(old.tasbeehSessions).getSingle();
    await old
        .into(old.tasbeehDayCounts)
        .insert(
          v1.TasbeehDayCountsCompanion.insert(
            sessionId: session.id,
            day: '2026-12-25',
            count: const Value(99),
          ),
        );
    const prayer = {
      'prayer.format': '1',
      'prayer.method': 'umm_al_qura',
      'prayer.location.latitude': '21.4225',
      'prayer.location.longitude': '39.8262',
      'prayer.location.time_zone': 'Asia/Riyadh',
      'tasbeeh.haptics': 'true',
    };
    for (final e in prayer.entries) {
      await old
          .into(old.userSettings)
          .insert(v1.UserSettingsCompanion.insert(key: e.key, value: e.value));
    }
    await old.close();

    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    final s = await db.select(db.tasbeehSessions).getSingle();
    expect((s.count, s.target), (99, 100));
    final days = await db.select(db.tasbeehDayCounts).get();
    expect((days.single.day, days.single.count), ('2026-12-25', 99));
    final settings = await db.select(db.userSettings).get();
    expect({for (final r in settings) r.key: r.value}, prayer);
    // الجداول الجديدة فارغة وقابلة للكتابة بعد الترقية.
    expect(await db.select(db.bookmarks).get(), isEmpty);
    expect(await db.select(db.syncOutbox).get(), isEmpty);
    await db.close();
  });

  test('بيانات v2 تبقى عند فتحها بالكود الحالي', () async {
    final schema = await verifier.schemaAt(2);
    final old = v2.DatabaseAtV2(schema.newConnection());
    final t0 = DateTime.utc(2026, 12, 28, 10).millisecondsSinceEpoch ~/ 1000;
    await old
        .into(old.notes)
        .insert(
          v2.NotesCompanion.insert(
            id: '0b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ownerId: 'owner-a',
            createdAt: t0,
            updatedAt: t0,
            refType: 'ayah',
            refKey: '2:255',
            body: 'ملاحظة',
          ),
        );
    await old.close();
    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    final notes = await db.select(db.notes).get();
    expect(
      (notes.single.refKey, notes.single.body, notes.single.version),
      ('2:255', 'ملاحظة', 1),
    );
    await db.close();
  });

  test(
    // Drift يعيد كتابة رقم الإصدار المخزّن إلى schemaVersion الحالي عند
    // الفتح؛ المهم أن البيانات لا تُحذف ولا تُعدّل.
    'قاعدة من إصدار أحدث تُفتح وتبقى بياناتها (الرجوع إلى نسخة أقدم)',
    () async {
      final schema = await verifier.schemaAt(2);
      final db1 = AtharDatabase(schema.newConnection());
      await db1
          .into(db1.userSettings)
          .insert(UserSettingsCompanion.insert(key: 'k', value: 'v'));
      // تحاكي قاعدة كتبها إصدار مستقبلي.
      await db1.customStatement('PRAGMA user_version = 7');
      await db1.close();

      final db = AtharDatabase(schema.newConnection());
      final rows = await db.select(db.userSettings).get();
      expect(rows.single.value, 'v');
      await db
          .into(db.bookmarks)
          .insert(
            BookmarksCompanion.insert(
              id: '1b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
              ownerId: 'o',
              createdAt: DateTime.utc(2026),
              updatedAt: DateTime.utc(2026),
              refType: 'ayah',
              refKey: '1:1',
            ),
          );
      expect(await db.select(db.bookmarks).get(), hasLength(1));
      await db.close();
    },
  );

  test('ترقية مكررة بعد الرجوع إلى v1 لا تفشل ولا تمس البيانات', () async {
    // تثبيت v1 فوق v2 يعيد user_version إلى 1 دون حذف جداول v2، فيُعيد
    // الإصدار الحالي خطوة v1→v2 على مخطط موجود. يجب أن تمر دون خطأ.
    final schema = await verifier.schemaAt(2);
    final v2db = v2.DatabaseAtV2(schema.newConnection());
    final t0 = DateTime.utc(2026, 12, 28, 12).millisecondsSinceEpoch ~/ 1000;
    await v2db
        .into(v2db.bookmarks)
        .insert(
          v2.BookmarksCompanion.insert(
            id: '2b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ownerId: 'owner-a',
            createdAt: t0,
            updatedAt: t0,
            refType: 'ayah',
            refKey: '2:255',
          ),
        );
    await v2db
        .into(v2db.notes)
        .insert(
          v2.NotesCompanion.insert(
            id: '3b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ownerId: 'owner-a',
            createdAt: t0,
            updatedAt: t0,
            refType: 'ayah',
            refKey: '2:255',
            body: 'تبقى',
          ),
        );
    await v2db
        .into(v2db.tasbeehSessions)
        .insert(
          v2.TasbeehSessionsCompanion.insert(
            count: const Value(33),
            startedAt: t0,
            updatedAt: t0,
          ),
        );
    await v2db
        .into(v2db.userSettings)
        .insert(
          v2.UserSettingsCompanion.insert(
            key: 'prayer.method',
            value: 'umm_al_qura',
          ),
        );
    await v2db.customStatement('PRAGMA user_version = 1');
    await v2db.close();

    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    expect((await db.select(db.bookmarks).getSingle()).refKey, '2:255');
    expect((await db.select(db.notes).getSingle()).body, 'تبقى');
    expect((await db.select(db.tasbeehSessions).getSingle()).count, 33);
    expect((await db.select(db.userSettings).getSingle()).value, 'umm_al_qura');
    await db.close();
  });

  test('ترقية مكررة بعد الرجوع إلى v2 لا تفشل ولا تمس الأسانيد', () async {
    final schema = await verifier.schemaAt(2);
    final db1 = AtharDatabase(schema.newConnection());
    final t = DateTime.utc(2026, 12, 29);
    await db1
        .into(db1.hadiths)
        .insert(
          HadithsCompanion.insert(
            id: '2b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ownerId: 'o',
            createdAt: t,
            updatedAt: t,
            title: 'عنوان اختبار',
            matn: 'نص اختبار',
            searchMatn: 'نص اختبار',
          ),
        );
    await db1.customStatement('PRAGMA user_version = 2');
    await db1.close();

    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    expect((await db.select(db.hadiths).getSingle()).title, 'عنوان اختبار');
    await db.close();
  });

  test('الترقية من v3 إلى v6 تطابق لقطة v6 وتبقى الأسانيد', () async {
    final schema = await verifier.schemaAt(3);
    // قاعدة v3 حقيقية بصنف اللقطة، لا بالكود الحالي.
    final db3 = v3.DatabaseAtV3(schema.newConnection());
    final t = DateTime.utc(2027, 1, 1).millisecondsSinceEpoch ~/ 1000;
    await db3
        .into(db3.hadiths)
        .insert(
          v3.HadithsCompanion.insert(
            id: '3b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ownerId: 'o',
            createdAt: t,
            updatedAt: t,
            title: 'عنوان اختبار',
            matn: 'نص اختبار',
            searchMatn: 'نص اختبار',
          ),
        );
    await db3.close();

    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    expect((await db.select(db.hadiths).getSingle()).title, 'عنوان اختبار');
    expect(await db.select(db.criticStatements).get(), isEmpty);
    await db.close();
  });

  test('ترقية مكررة بعد الرجوع إلى v3 لا تفشل ولا تمس أقوال النقاد', () async {
    final schema = await verifier.schemaAt(3);
    final db1 = AtharDatabase(schema.newConnection());
    final t = DateTime.utc(2027, 1, 1);
    await db1
        .into(db1.criticStatements)
        .insert(
          CriticStatementsCompanion.insert(
            id: '4b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ownerId: 'o',
            createdAt: t,
            updatedAt: t,
            narratorId: const Value('5b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c'),
            critic: 'ناقد اختبار',
            statement: 'قول اختبار',
            sourceId: '6b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
          ),
        );
    await db1.customStatement('PRAGMA user_version = 3');
    await db1.close();

    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    expect(
      (await db.select(db.criticStatements).getSingle()).statement,
      'قول اختبار',
    );
    await db.close();
  });

  test('الترقية من v4 إلى v6 تطابق لقطة v6 وتبقى أقوال النقاد', () async {
    final schema = await verifier.schemaAt(4);
    // قاعدة v4 حقيقية بصنف اللقطة، لا بالكود الحالي.
    final db4 = v4.DatabaseAtV4(schema.newConnection());
    final t = DateTime.utc(2027, 1, 2).millisecondsSinceEpoch ~/ 1000;
    await db4
        .into(db4.criticStatements)
        .insert(
          v4.CriticStatementsCompanion.insert(
            id: '7b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ownerId: 'o',
            createdAt: t,
            updatedAt: t,
            narratorId: const Value('5b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c'),
            critic: 'ناقد اختبار',
            statement: 'قول اختبار',
            sourceId: '6b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
          ),
        );
    await db4.close();

    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    expect(
      (await db.select(db.criticStatements).getSingle()).statement,
      'قول اختبار',
    );
    expect(await db.select(db.ayahHadithLinks).get(), isEmpty);
    await db.close();
  });

  test('ترقية مكررة بعد الرجوع إلى v4 لا تفشل ولا تمس روابط الآيات', () async {
    final schema = await verifier.schemaAt(4);
    final db1 = AtharDatabase(schema.newConnection());
    final t = DateTime.utc(2027, 1, 2);
    await db1
        .into(db1.ayahHadithLinks)
        .insert(
          AyahHadithLinksCompanion.insert(
            id: '8b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ownerId: 'o',
            createdAt: t,
            updatedAt: t,
            ayahKey: '2:255',
            hadithId: '3b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            sourceId: '6b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
          ),
        );
    await db1.customStatement('PRAGMA user_version = 4');
    await db1.close();

    final db = AtharDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 6);
    expect((await db.select(db.ayahHadithLinks).getSingle()).ayahKey, '2:255');
    await db.close();
  });

  test(
    'SQLite refuses malformed ayah keys, as the server and Dart do',
    () async {
      final db = AtharDatabase(NativeDatabase.memory());
      final t = DateTime.utc(2027, 1, 2);
      // إدخال مباشر بـSQL: يختبر قيد SQLite نفسه لا تحقق Drift قبله.
      Future<void> put(String key, int i) => db.customStatement(
        'INSERT INTO ayah_hadith_links (id, owner_id, created_at, updated_at, '
        'ayah_key, hadith_id, source_id) VALUES (?, ?, ?, ?, ?, ?, ?)',
        [
          '9b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b${i.toString().padLeft(2, '0')}',
          'o',
          t.millisecondsSinceEpoch ~/ 1000,
          t.millisecondsSinceEpoch ~/ 1000,
          key,
          '3b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
          '6b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
        ],
      );
      var i = 0;
      for (final ok in ['1:1', '2:255', '2:286', '114:6']) {
        await put(ok, i++);
      }
      for (final bad in [
        '02:255',
        '2:0',
        '0:1',
        '115:1',
        '2:287',
        '1:1:1',
        'a:1',
        '2:',
        ':2',
        '2-255',
        '1234:1',
      ]) {
        await expectLater(
          put(bad, i++),
          throwsA(isA<SqliteException>()),
          reason: bad,
        );
      }
      expect(await db.select(db.ayahHadithLinks).get(), hasLength(4));
      await db.close();
    },
  );

  test(
    'الترقية من v5 إلى v6 تطابق لقطة v6 وتبقى المفضلة وروابط الآيات',
    () async {
      final schema = await verifier.schemaAt(5);
      // قاعدة v5 حقيقية بصنف اللقطة: مفضلة وربط آية، ثم إعادة بناء favorites.
      final db5 = v5.DatabaseAtV5(schema.newConnection());
      final t = DateTime.utc(2027, 1, 3).millisecondsSinceEpoch ~/ 1000;
      await db5
          .into(db5.favorites)
          .insert(
            v5.FavoritesCompanion.insert(
              id: '1c7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
              ownerId: 'o',
              createdAt: t,
              updatedAt: t,
              refType: 'ayah',
              refKey: '2:255',
            ),
          );
      await db5
          .into(db5.ayahHadithLinks)
          .insert(
            v5.AyahHadithLinksCompanion.insert(
              id: '2c7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
              ownerId: 'o',
              createdAt: t,
              updatedAt: t,
              ayahKey: '2:255',
              hadithId: '3b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
              sourceId: '6b7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ),
          );
      await db5.close();

      final db = AtharDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 6);
      final fav = await db.select(db.favorites).getSingle();
      expect(
        (fav.id, fav.refType, fav.refKey),
        ('1c7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c', 'ayah', '2:255'),
      );
      expect(
        (await db.select(db.ayahHadithLinks).getSingle()).ayahKey,
        '2:255',
      );
      expect(
        await db.select(db.fiqhIssues).get(),
        isEmpty,
        reason: 'no bundled fiqh content',
      );
      // المفضلة تقبل الآن مسائل الموسوعة.
      await db
          .into(db.favorites)
          .insert(
            FavoritesCompanion.insert(
              id: '4c7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
              ownerId: 'o',
              createdAt: DateTime.utc(2027, 1, 3),
              updatedAt: DateTime.utc(2027, 1, 3),
              refType: 'fiqh_issue',
              refKey: '5c7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ),
          );
      expect(await db.select(db.favorites).get(), hasLength(2));
      await db.close();
    },
  );

  test(
    'ترقية مكررة بعد الرجوع إلى v5 لا تفشل ولا تمس المسائل والمفضلة',
    () async {
      final schema = await verifier.schemaAt(5);
      final db1 = AtharDatabase(schema.newConnection());
      final t = DateTime.utc(2027, 1, 3);
      await db1
          .into(db1.fiqhIssues)
          .insert(
            FiqhIssuesCompanion.insert(
              id: '6c7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
              ownerId: 'o',
              createdAt: t,
              updatedAt: t,
              title: 'مسألة اختبار',
              chapter: 'taharah',
              searchText: 'مسالة اختبار',
            ),
          );
      await db1
          .into(db1.favorites)
          .insert(
            FavoritesCompanion.insert(
              id: '7c7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
              ownerId: 'o',
              createdAt: t,
              updatedAt: t,
              refType: 'fiqh_issue',
              refKey: '6c7f2a1c-3d4e-4f5a-8b6c-7d8e9f0a1b2c',
            ),
          );
      await db1.customStatement('PRAGMA user_version = 5');
      await db1.close();

      final db = AtharDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 6);
      expect(
        (await db.select(db.fiqhIssues).getSingle()).title,
        'مسألة اختبار',
      );
      expect((await db.select(db.favorites).getSingle()).refType, 'fiqh_issue');
      await db.close();
    },
  );
}
