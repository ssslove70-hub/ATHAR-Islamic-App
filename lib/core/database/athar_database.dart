import 'package:drift/drift.dart';

import '../../features/tasbeeh/data/tasbeeh_tables.dart';
import 'user_data_tables.dart';
import 'user_settings_table.dart';

part 'athar_database.g.dart';

/// قاعدة البيانات المحلية لأثر (Drift / SQLite). تعمل دون إنترنت ودون حساب.
///
/// الإصدارات:
/// - 1: المسبحة و`user_settings`.
/// - 2: بيانات المستخدم القابلة للمزامنة و`sync_outbox`. إضافة فقط: جداول
///   الإصدار 1 لا تتغير.
@DriftDatabase(
  tables: [
    TasbeehSessions,
    TasbeehDayCounts,
    UserSettings,
    Bookmarks,
    Favorites,
    Notes,
    ReadingPositions,
    UserPlans,
    SyncOutbox,
  ],
)
class AtharDatabase extends _$AtharDatabase {
  AtharDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      // قاعدة من إصدار أحدث (بعد الرجوع إلى نسخة أقدم من التطبيق): لا يُحذف
      // ولا يُعدَّل شيء. الإصدارات إضافية فقط، فجداول هذا الإصدار موجودة.
      if (from > to) return;
      if (from < 2) {
        for (final TableInfo<Table, Object?> table in [
          bookmarks,
          favorites,
          notes,
          readingPositions,
          userPlans,
          syncOutbox,
        ]) {
          await m.createTable(table);
        }
        for (final index in [
          bookmarksOwnerRef,
          favoritesOwnerRef,
          notesOwnerRef,
          readingPositionsOwnerScope,
          userPlansOwner,
          syncOutboxDue,
        ]) {
          await m.createIndex(index);
        }
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
