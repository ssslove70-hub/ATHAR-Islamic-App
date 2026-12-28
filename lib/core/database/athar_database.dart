import 'package:drift/drift.dart';

import '../../features/tasbeeh/data/tasbeeh_tables.dart';
import 'user_settings_table.dart';

part 'athar_database.g.dart';

/// قاعدة البيانات المحلية لأثر (Drift / SQLite). تعمل دون إنترنت ودون حساب.
@DriftDatabase(tables: [TasbeehSessions, TasbeehDayCounts, UserSettings])
class AtharDatabase extends _$AtharDatabase {
  AtharDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
