import 'dart:convert';

import 'package:drift/drift.dart';

import '../database/athar_database.dart';
import 'ids.dart';
import 'user_data.dart';

enum PlanStatus {
  active,
  paused,
  done;

  static PlanStatus fromSql(String s) => values.byName(s);
}

/// خطط المستخدم. [UserPlan.payload] كائن JSON يفسّره مستهلك الخطة بحسب
/// [UserPlan.kind]؛ المستودع يتحقق فقط أنه كائن JSON صالح.
class UserPlansRepository extends UserDataRepository {
  UserPlansRepository(super.db, super.ownerId, {super.clock});

  static String _encode(Map<String, Object?> payload) => jsonEncode(payload);

  static void _checkText(String name, String v, int max) {
    if (v.trim().isEmpty || v.length > max) throw ArgumentError.value(v, name);
  }

  Stream<List<UserPlan>> watchAll({PlanStatus? status}) {
    final q = db.select(db.userPlans)
      ..where((t) => t.ownerId.equals(ownerId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    if (status != null) q.where((t) => t.status.equals(status.name));
    return q.watch();
  }

  Future<List<UserPlan>> all({PlanStatus? status}) =>
      watchAll(status: status).first;

  Future<UserPlan> create({
    required String kind,
    required String title,
    required Map<String, Object?> payload,
  }) {
    _checkText('kind', kind, 40);
    _checkText('title', title, 200);
    final json = _encode(payload);
    return db.transaction(() async {
      final t = stamp();
      final id = newUuidV4();
      final row = await db
          .into(db.userPlans)
          .insertReturning(
            UserPlansCompanion.insert(
              id: id,
              ownerId: ownerId,
              createdAt: t,
              updatedAt: t,
              kind: kind,
              title: title.trim(),
              payload: json,
              status: PlanStatus.active.name,
            ),
          );
      await recordChange(SyncEntity.userPlans, row, rowId: id, deleted: false);
      return row;
    });
  }

  Future<UserPlan> update(
    String id, {
    String? title,
    Map<String, Object?>? payload,
    PlanStatus? status,
  }) {
    if (title != null) _checkText('title', title, 200);
    return db.transaction(() async {
      final rows =
          await (db.update(db.userPlans)..where(
                (t) =>
                    t.id.equals(id) &
                    t.ownerId.equals(ownerId) &
                    t.deletedAt.isNull(),
              ))
              .writeReturning(
                UserPlansCompanion.custom(
                  title: title == null ? null : Variable(title.trim()),
                  payload: payload == null ? null : Variable(_encode(payload)),
                  status: status == null ? null : Variable(status.name),
                  updatedAt: Variable(stamp()),
                  version: db.userPlans.version + const Constant(1),
                ),
              );
      if (rows.isEmpty) throw StateError('no live plan $id for this owner');
      final bumped = rows;
      await recordChange(
        SyncEntity.userPlans,
        bumped.single,
        rowId: id,
        deleted: false,
      );
      return bumped.single;
    });
  }

  Future<bool> delete(String id) => db.transaction(() async {
    final t = stamp();
    final rows =
        await (db.update(db.userPlans)..where(
              (r) =>
                  r.id.equals(id) &
                  r.ownerId.equals(ownerId) &
                  r.deletedAt.isNull(),
            ))
            .writeReturning(
              UserPlansCompanion.custom(
                deletedAt: Variable(t),
                updatedAt: Variable(t),
                version: db.userPlans.version + const Constant(1),
              ),
            );
    if (rows.isEmpty) return false;
    await recordChange(
      SyncEntity.userPlans,
      rows.single,
      rowId: id,
      deleted: true,
    );
    return true;
  });
}
