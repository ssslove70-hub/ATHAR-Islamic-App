import 'package:drift/drift.dart';

import '../database/athar_database.dart';
import 'ids.dart';
import 'user_data.dart';

/// آخر موضع قراءة لكل نطاق (مثل `quran`) ولكل مستخدم: صف حي واحد يُحدَّث.
class ReadingPositionRepository extends UserDataRepository {
  ReadingPositionRepository(super.db, super.ownerId, {super.clock});

  static void _check(String scope, String refKey) {
    if (scope.isEmpty || scope.length > 40) {
      throw ArgumentError.value(scope, 'scope');
    }
    if (refKey.trim().isEmpty || refKey.length > 200) {
      throw ArgumentError.value(refKey, 'refKey');
    }
  }

  Future<ReadingPosition?> _row(String scope) =>
      (db.select(db.readingPositions)..where(
            (t) =>
                t.ownerId.equals(ownerId) &
                t.scope.equals(scope) &
                t.deletedAt.isNull(),
          ))
          .getSingleOrNull();

  Future<String?> get(String scope) async => (await _row(scope))?.refKey;

  Stream<String?> watch(String scope) =>
      (db.select(db.readingPositions)..where(
            (t) =>
                t.ownerId.equals(ownerId) &
                t.scope.equals(scope) &
                t.deletedAt.isNull(),
          ))
          .watchSingleOrNull()
          .map((r) => r?.refKey);

  /// يحفظ الموضع. لا يكتب شيئًا إن لم يتغير، فلا يمتلئ سجل المزامنة.
  Future<void> set(String scope, String refKey) {
    _check(scope, refKey);
    return db.transaction(() async {
      final current = await _row(scope);
      if (current?.refKey == refKey) return;
      final t = stamp();
      if (current == null) {
        final id = newUuidV4();
        final row = await db
            .into(db.readingPositions)
            .insertReturning(
              ReadingPositionsCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: t,
                updatedAt: t,
                scope: scope,
                refKey: refKey,
              ),
            );
        await recordChange(
          SyncEntity.readingPositions,
          row,
          rowId: id,
          deleted: false,
        );
        return;
      }
      final rows =
          await (db.update(
            db.readingPositions,
          )..where((r) => r.id.equals(current.id))).writeReturning(
            ReadingPositionsCompanion.custom(
              refKey: Variable(refKey),
              updatedAt: Variable(t),
              version: db.readingPositions.version + const Constant(1),
            ),
          );
      await recordChange(
        SyncEntity.readingPositions,
        rows.single,
        rowId: current.id,
        deleted: false,
      );
    });
  }

  /// مسح الموضع (حذف منطقي).
  Future<void> clear(String scope) => db.transaction(() async {
    final current = await _row(scope);
    if (current == null) return;
    final t = stamp();
    final rows =
        await (db.update(
          db.readingPositions,
        )..where((r) => r.id.equals(current.id))).writeReturning(
          ReadingPositionsCompanion.custom(
            deletedAt: Variable(t),
            updatedAt: Variable(t),
            version: db.readingPositions.version + const Constant(1),
          ),
        );
    await recordChange(
      SyncEntity.readingPositions,
      rows.single,
      rowId: current.id,
      deleted: true,
    );
  });
}
