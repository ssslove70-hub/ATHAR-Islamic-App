import 'package:drift/drift.dart';

import '../database/athar_database.dart';
import 'ids.dart';
import 'user_data.dart';

/// ملاحظات المستخدم الخاصة على المراجع. تبقى على الجهاز حتى تُفعَّل
/// المزامنة بحساب.
class NotesRepository extends UserDataRepository {
  NotesRepository(super.db, super.ownerId, {super.clock});

  static const maxLength = 20000;

  static String _checkBody(String body) {
    final b = body.trim();
    if (b.isEmpty || b.length > maxLength) {
      throw ArgumentError.value(body.length, 'body', 'must be 1..$maxLength');
    }
    return b;
  }

  SimpleSelectStatement<$NotesTable, Note> _live() =>
      db.select(db.notes)
        ..where((t) => t.ownerId.equals(ownerId) & t.deletedAt.isNull());

  /// ملاحظات مرجع، الأقدم أولًا (الأصل قبل نسخ التعارض).
  Stream<List<Note>> watchFor(ContentRef ref) =>
      (_live()
            ..where(
              (t) => t.refType.equals(ref.type.sql) & t.refKey.equals(ref.key),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  Future<List<Note>> forRef(ContentRef ref) => watchFor(ref).first;

  Stream<List<Note>> watchAll() =>
      (_live()..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();

  Future<Note> create(ContentRef ref, String body) {
    final b = _checkBody(body);
    return db.transaction(() async {
      final t = stamp();
      final id = newUuidV4();
      final row = await db
          .into(db.notes)
          .insertReturning(
            NotesCompanion.insert(
              id: id,
              ownerId: ownerId,
              createdAt: t,
              updatedAt: t,
              refType: ref.type.sql,
              refKey: ref.key,
              body: b,
            ),
          );
      await recordChange(SyncEntity.notes, row, rowId: id, deleted: false);
      return row;
    });
  }

  /// يعدّل نص ملاحظة حية لهذا المستخدم. يرمي [StateError] إن لم توجد.
  Future<Note> edit(String id, String body) {
    final b = _checkBody(body);
    return db.transaction(() async {
      final rows =
          await (db.update(db.notes)..where(
                (t) =>
                    t.id.equals(id) &
                    t.ownerId.equals(ownerId) &
                    t.deletedAt.isNull(),
              ))
              .writeReturning(
                NotesCompanion.custom(
                  body: Variable(b),
                  updatedAt: Variable(stamp()),
                  version: db.notes.version + const Constant(1),
                ),
              );
      if (rows.isEmpty) throw StateError('no live note $id for this owner');
      await recordChange(
        SyncEntity.notes,
        rows.single,
        rowId: id,
        deleted: false,
      );
      return rows.single;
    });
  }

  /// حذف منطقي؛ النص يبقى في القاعدة. يعيد `false` إن لم توجد.
  Future<bool> delete(String id) => db.transaction(() async {
    final t = stamp();
    final rows =
        await (db.update(db.notes)..where(
              (r) =>
                  r.id.equals(id) &
                  r.ownerId.equals(ownerId) &
                  r.deletedAt.isNull(),
            ))
            .writeReturning(
              NotesCompanion.custom(
                deletedAt: Variable(t),
                updatedAt: Variable(t),
                version: db.notes.version + const Constant(1),
              ),
            );
    if (rows.isEmpty) return false;
    await recordChange(SyncEntity.notes, rows.single, rowId: id, deleted: true);
    return true;
  });
}
