import 'dart:io';

import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/database/database_provider.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// نص عام للاختبار فقط (ليس متن ذكر).
const _sampleText = 'نص تجريبي للاختبار';

final _t0 = DateTime(2026, 12, 25, 9, 30);

TasbeehSessionsCompanion _session({
  String? text = _sampleText,
  int? target,
  int count = 0,
  DateTime? endedAt,
}) {
  return TasbeehSessionsCompanion.insert(
    dhikrText: Value(text),
    target: Value(target),
    count: Value(count),
    startedAt: _t0,
    updatedAt: _t0,
    endedAt: Value(endedAt),
  );
}

Future<TasbeehSession?> _active(AtharDatabase db) =>
    (db.select(db.tasbeehSessions)..where((s) => s.endedAt.isNull()))
        .getSingleOrNull();

void main() {
  group('AtharDatabase schema', () {
    late AtharDatabase db;

    setUp(() => db = AtharDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    // v2 (المرحلة 3) أضاف جداول بيانات المستخدم دون تغيير جداول v1.
    test('schemaVersion is 6', () {
      expect(db.schemaVersion, 6);
    });

    test('creates exactly the v1, v2 user-data, v3 isnad, v4, v5 and v6 tables and indexes', () async {
      final rows = await db
          .customSelect(
            'SELECT type, name FROM sqlite_master '
            "WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name",
          )
          .get();
      final objects = rows.map((r) => '${r.read<String>('type')}:${r.read<String>('name')}').toList();
      expect(objects, [
        'index:ayah_hadith_links_ayah',
        'index:bookmarks_owner_ref',
        'index:critic_statements_target',
        'index:favorites_owner_ref',
        'index:fiqh_editorial_notes_issue',
        'index:fiqh_evidences_issue',
        'index:fiqh_issues_chapter',
        'index:fiqh_positions_issue',
        'index:hadiths_search',
        'index:isnad_positions_name',
        'index:isnad_positions_narrator',
        'index:isnads_hadith',
        'index:madars_hadith',
        'index:narrator_links_pair',
        'index:narrators_search',
        'index:notes_owner_ref',
        'index:reading_positions_owner_scope',
        'index:scholarly_revisions_row',
        'index:scholarly_sources_search',
        'index:sync_outbox_due',
        'index:tasbeeh_sessions_single_active',
        'index:user_plans_owner',
        'table:ayah_hadith_links',
        'table:bookmarks',
        'table:critic_statements',
        'table:favorites',
        'table:fiqh_editorial_notes',
        'table:fiqh_evidences',
        'table:fiqh_issues',
        'table:fiqh_positions',
        'table:hadith_relations',
        'table:hadiths',
        'table:isnad_positions',
        'table:isnads',
        'table:madars',
        'table:narrator_links',
        'table:narrators',
        'table:notes',
        'table:reading_positions',
        'table:scholarly_revisions',
        'table:scholarly_sources',
        'table:sync_outbox',
        'table:tasbeeh_day_counts',
        'table:tasbeeh_sessions',
        'table:user_plans',
        'table:user_settings',
      ]);
    });

    test('foreign keys are enforced', () async {
      final fk = await db.customSelect('PRAGMA foreign_keys').getSingle();
      expect(fk.data.values.single, 1);
      await expectLater(
        db.into(db.tasbeehDayCounts).insert(
              TasbeehDayCountsCompanion.insert(sessionId: 999, day: '2026-12-25'),
            ),
        throwsA(isA<SqliteException>()),
      );
    });

    test('check constraints reject a negative count and an out-of-range target', () async {
      await expectLater(
        db.into(db.tasbeehSessions).insert(_session(count: -1)),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db.into(db.tasbeehSessions).insert(_session(target: 0)),
        throwsA(isA<SqliteException>()),
      );
      await expectLater(
        db.into(db.tasbeehSessions).insert(_session(target: 100000)),
        throwsA(isA<SqliteException>()),
      );
    });

    test('user settings store key/value pairs', () async {
      await db.into(db.userSettings).insertOnConflictUpdate(
            UserSettingsCompanion.insert(key: 'tasbeeh.haptics', value: 'true'),
          );
      await db.into(db.userSettings).insertOnConflictUpdate(
            UserSettingsCompanion.insert(key: 'tasbeeh.haptics', value: 'false'),
          );
      final all = await db.select(db.userSettings).get();
      expect(all.single.key, 'tasbeeh.haptics');
      expect(all.single.value, 'false');
    });
  });

  group('tasbeeh sessions', () {
    late AtharDatabase db;

    setUp(() => db = AtharDatabase(NativeDatabase.memory()));
    tearDown(() => db.close());

    test('creates a session and restores it as the active one', () async {
      final id = await db.into(db.tasbeehSessions).insert(_session(target: 33));
      await (db.update(db.tasbeehSessions)..where((s) => s.id.equals(id)))
          .write(const TasbeehSessionsCompanion(count: Value(12)));

      final active = await _active(db);
      expect(active, isNotNull);
      expect(active!.id, id);
      expect(active.dhikrText, _sampleText);
      expect(active.dhikrRef, isNull);
      expect(active.target, 33);
      expect(active.count, 12);
      expect(active.startedAt, _t0);
    });

    test('allows only one active session', () async {
      await db.into(db.tasbeehSessions).insert(_session());
      await expectLater(
        db.into(db.tasbeehSessions).insert(_session()),
        throwsA(isA<SqliteException>()),
      );
      // A finished session does not count as active.
      await db.into(db.tasbeehSessions).insert(_session(endedAt: _t0));
      final all = await db.select(db.tasbeehSessions).get();
      expect(all, hasLength(2));
      expect(all.where((s) => s.endedAt == null), hasLength(1));
    });

    test('ending the active session lets a new one start', () async {
      final first = await db.into(db.tasbeehSessions).insert(_session(count: 33));
      await (db.update(db.tasbeehSessions)..where((s) => s.id.equals(first)))
          .write(TasbeehSessionsCompanion(endedAt: Value(_t0)));
      final second = await db.into(db.tasbeehSessions).insert(_session());
      expect((await _active(db))!.id, second);
    });

    test('day counts are kept per session and day, and deleted with the session', () async {
      final id = await db.into(db.tasbeehSessions).insert(_session());
      for (final day in ['2026-12-24', '2026-12-25']) {
        await db.into(db.tasbeehDayCounts).insert(
              TasbeehDayCountsCompanion.insert(sessionId: id, day: day, count: const Value(5)),
            );
      }
      await expectLater(
        db.into(db.tasbeehDayCounts).insert(
              TasbeehDayCountsCompanion.insert(sessionId: id, day: '2026-12-25'),
            ),
        throwsA(isA<SqliteException>()),
      );
      expect(await db.select(db.tasbeehDayCounts).get(), hasLength(2));

      await (db.delete(db.tasbeehSessions)..where((s) => s.id.equals(id))).go();
      expect(await db.select(db.tasbeehDayCounts).get(), isEmpty);
    });
  });

  group('persistence on disk', () {
    late Directory dir;

    setUp(() => dir = Directory.systemTemp.createTempSync('athar_db_test'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('a saved session survives closing and reopening the database', () async {
      final file = File('${dir.path}/$atharDatabaseFileName');

      final first = AtharDatabase(NativeDatabase(file));
      await first.into(first.tasbeehSessions).insert(_session(target: 100, count: 42));
      await first.into(first.userSettings).insert(
            UserSettingsCompanion.insert(key: 'tasbeeh.sound', value: 'false'),
          );
      await first.close();

      final reopened = AtharDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final active = await _active(reopened);
      expect(active, isNotNull);
      expect(active!.count, 42);
      expect(active.target, 100);
      expect(active.dhikrText, _sampleText);
      final setting = await reopened.select(reopened.userSettings).getSingle();
      expect(setting.value, 'false');
    });
  });

  test('atharDatabaseProvider can be overridden with an in-memory database', () async {
    final container = ProviderContainer(
      overrides: [
        atharDatabaseProvider.overrideWithValue(AtharDatabase(NativeDatabase.memory())),
      ],
    );
    addTearDown(container.dispose);
    final db = container.read(atharDatabaseProvider);
    await db.into(db.tasbeehSessions).insert(_session());
    expect(await db.select(db.tasbeehSessions).get(), hasLength(1));
  });
}
