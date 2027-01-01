import 'dart:convert';

import 'package:drift/drift.dart';

import '../../features/isnad/data/isnad_sync.dart';
import '../database/athar_database.dart';
import 'user_data.dart';

/// نتيجة نقل بيانات الضيف إلى حساب.
class GuestClaimResult {
  const GuestClaimResult({required this.moved, required this.merged});

  /// سجلات صار صاحبها الحساب.
  final int moved;

  /// سجلات للضيف كان مثلها عند الحساب (العلامة نفسها، أو موضع أقدم)،
  /// فحُذفت منطقيًا ولم تُكرَّر. لا يضيع منها نص مستخدم.
  final int merged;
}

/// ينقل كل بيانات [guestId] إلى [accountId] في معاملة واحدة.
///
/// - العلامات والمفضلة: المرجع الموجود عند الحساب يبقى، ونسخة الضيف تُحذف
///   منطقيًا.
/// - موضع القراءة: الأحدث يبقى لكل نطاق.
/// - الملاحظات والخطط: تُنقل كلها.
/// - المحتوى العلمي (مسودات الضيف وما أرسله للمراجعة) وسجل مراجعاته: يُنقل
///   كله، ويتبعه فهرس `isnad_positions`. لا اعتماد عند الضيف أصلًا.
/// - سجلات الضيف في `sync_outbox` تُستبدل بسجل حالة كاملة لكل سجل منقول،
///   لأن الضيف لم يُزامن قط.
///
/// المعاملة كلها أو لا شيء: عند أي خطأ لا يتغير صف واحد.
Future<GuestClaimResult> claimGuestData(
  AtharDatabase db, {
  required String guestId,
  required String accountId,
  Clock? clock,
}) {
  if (guestId.isEmpty || accountId.isEmpty || guestId == accountId) {
    throw ArgumentError('guestId and accountId must differ and be non-empty');
  }
  final now = clock ?? DateTime.now;
  return db.transaction(() async {
    final t0 = now().toUtc();
    final t = DateTime.utc(
      t0.year,
      t0.month,
      t0.day,
      t0.hour,
      t0.minute,
      t0.second,
    );
    var moved = 0;
    var merged = 0;

    await (db.delete(
      db.syncOutbox,
    )..where((o) => o.ownerId.equals(guestId))).go();

    Future<void> log(
      String entity,
      DataClass row,
      String id,
      bool deleted,
      String owner,
    ) => db
        .into(db.syncOutbox)
        .insert(
          SyncOutboxCompanion.insert(
            entity: entity,
            rowId: id,
            ownerId: owner,
            op: deleted ? SyncOp.delete : SyncOp.upsert,
            payload: jsonEncode(row.toJson()),
            createdAt: t,
          ),
        );

    // العلامات.
    for (final g in await (db.select(
      db.bookmarks,
    )..where((r) => r.ownerId.equals(guestId))).get()) {
      final dup =
          g.deletedAt == null &&
          await (db.select(db.bookmarks)..where(
                    (r) =>
                        r.ownerId.equals(accountId) &
                        r.refType.equals(g.refType) &
                        r.refKey.equals(g.refKey) &
                        r.deletedAt.isNull(),
                  ))
                  .getSingleOrNull() !=
              null;
      final row =
          (await (db.update(
                db.bookmarks,
              )..where((r) => r.id.equals(g.id))).writeReturning(
                BookmarksCompanion.custom(
                  ownerId: Variable(accountId),
                  deletedAt: dup ? Variable(t) : null,
                  updatedAt: Variable(t),
                  version: db.bookmarks.version + const Constant(1),
                ),
              ))
              .single;
      if (dup) {
        merged++;
      } else {
        moved++;
      }
      await log(
        SyncEntity.bookmarks,
        row,
        g.id,
        row.deletedAt != null,
        accountId,
      );
    }

    // المفضلة.
    for (final g in await (db.select(
      db.favorites,
    )..where((r) => r.ownerId.equals(guestId))).get()) {
      final dup =
          g.deletedAt == null &&
          await (db.select(db.favorites)..where(
                    (r) =>
                        r.ownerId.equals(accountId) &
                        r.refType.equals(g.refType) &
                        r.refKey.equals(g.refKey) &
                        r.deletedAt.isNull(),
                  ))
                  .getSingleOrNull() !=
              null;
      final row =
          (await (db.update(
                db.favorites,
              )..where((r) => r.id.equals(g.id))).writeReturning(
                FavoritesCompanion.custom(
                  ownerId: Variable(accountId),
                  deletedAt: dup ? Variable(t) : null,
                  updatedAt: Variable(t),
                  version: db.favorites.version + const Constant(1),
                ),
              ))
              .single;
      if (dup) {
        merged++;
      } else {
        moved++;
      }
      await log(
        SyncEntity.favorites,
        row,
        g.id,
        row.deletedAt != null,
        accountId,
      );
    }

    // مواضع القراءة: الأحدث لكل نطاق.
    for (final g in await (db.select(
      db.readingPositions,
    )..where((r) => r.ownerId.equals(guestId))).get()) {
      var guestLoses = false;
      if (g.deletedAt == null) {
        final mine =
            await (db.select(db.readingPositions)..where(
                  (r) =>
                      r.ownerId.equals(accountId) &
                      r.scope.equals(g.scope) &
                      r.deletedAt.isNull(),
                ))
                .getSingleOrNull();
        if (mine != null) {
          if (mine.updatedAt.isAfter(g.updatedAt)) {
            guestLoses = true;
          } else {
            final old =
                (await (db.update(
                      db.readingPositions,
                    )..where((r) => r.id.equals(mine.id))).writeReturning(
                      ReadingPositionsCompanion.custom(
                        deletedAt: Variable(t),
                        updatedAt: Variable(t),
                        version:
                            db.readingPositions.version + const Constant(1),
                      ),
                    ))
                    .single;
            merged++;
            await log(
              SyncEntity.readingPositions,
              old,
              mine.id,
              true,
              accountId,
            );
          }
        }
      }
      final row =
          (await (db.update(
                db.readingPositions,
              )..where((r) => r.id.equals(g.id))).writeReturning(
                ReadingPositionsCompanion.custom(
                  ownerId: Variable(accountId),
                  deletedAt: guestLoses ? Variable(t) : null,
                  updatedAt: Variable(t),
                  version: db.readingPositions.version + const Constant(1),
                ),
              ))
              .single;
      if (guestLoses) {
        merged++;
      } else {
        moved++;
      }
      await log(
        SyncEntity.readingPositions,
        row,
        g.id,
        row.deletedAt != null,
        accountId,
      );
    }

    // الملاحظات.
    for (final g in await (db.select(
      db.notes,
    )..where((r) => r.ownerId.equals(guestId))).get()) {
      final row =
          (await (db.update(
                db.notes,
              )..where((r) => r.id.equals(g.id))).writeReturning(
                NotesCompanion.custom(
                  ownerId: Variable(accountId),
                  updatedAt: Variable(t),
                  version: db.notes.version + const Constant(1),
                ),
              ))
              .single;
      moved++;
      await log(SyncEntity.notes, row, g.id, row.deletedAt != null, accountId);
    }

    // الخطط.
    for (final g in await (db.select(
      db.userPlans,
    )..where((r) => r.ownerId.equals(guestId))).get()) {
      final row =
          (await (db.update(
                db.userPlans,
              )..where((r) => r.id.equals(g.id))).writeReturning(
                UserPlansCompanion.custom(
                  ownerId: Variable(accountId),
                  updatedAt: Variable(t),
                  version: db.userPlans.version + const Constant(1),
                ),
              ))
              .single;
      moved++;
      await log(
        SyncEntity.userPlans,
        row,
        g.id,
        row.deletedAt != null,
        accountId,
      );
    }

    // المحتوى العلمي: يتغير الصاحب وحده، وتبقى الحالة والنص كما هما.
    for (final entity in SyncEntity.scholarly) {
      final ids = await db
          .customSelect(
            'SELECT id FROM $entity WHERE owner_id = ?',
            variables: [Variable.withString(guestId)],
          )
          .get();
      await db.customUpdate(
        'UPDATE $entity SET owner_id = ?, updated_at = ?, '
        'version = version + 1 WHERE owner_id = ?',
        variables: [
          Variable.withString(accountId),
          Variable.withDateTime(t),
          Variable.withString(guestId),
        ],
        updateKind: UpdateKind.update,
      );
      for (final r in ids) {
        final id = r.read<String>('id');
        final json = (await IsnadSync.localJson(db, entity, id))!;
        moved++;
        await db
            .into(db.syncOutbox)
            .insert(
              SyncOutboxCompanion.insert(
                entity: entity,
                rowId: id,
                ownerId: accountId,
                op: json['deletedAt'] != null ? SyncOp.delete : SyncOp.upsert,
                payload: jsonEncode(json),
                createdAt: t,
              ),
            );
      }
    }
    await (db.update(db.isnadPositions)
          ..where((p) => p.ownerId.equals(guestId)))
        .write(IsnadPositionsCompanion(ownerId: Value(accountId)));

    return GuestClaimResult(moved: moved, merged: merged);
  });
}
