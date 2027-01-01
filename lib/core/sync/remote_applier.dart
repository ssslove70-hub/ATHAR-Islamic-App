import 'dart:convert';

import 'package:drift/drift.dart';

import '../data/ids.dart';
import '../data/user_data.dart';
import '../../features/isnad/data/isnad_sync.dart';
import '../database/athar_database.dart';
import 'conflict_resolver.dart';

/// ما حدث لسجل وارد من الخادم.
enum RemoteOutcome {
  /// سجل جديد على هذا الجهاز.
  inserted,

  /// نسخة الخادم أحدث فحلّت محل المحلية.
  replaced,

  /// النسخة المحلية أحدث؛ تبقى وتُدفع لاحقًا.
  keptLocal,

  /// ملاحظة عُدّلت على الجهازين: نسخة الخادم في مكانها، والنسخة المحلية
  /// محفوظة ملاحظةً ثانية تشير إلى الأصل.
  keptBothNotes,

  /// محتوى علمي معتمد لمستخدم آخر: نسخة للقراءة فقط.
  sharedApproved,

  /// محتوى علمي لمستخدم آخر لم يعد معتمدًا: أُزيلت نسخته المحلية أو لم تُكتب.
  sharedWithdrawn,
}

/// يطبّق سجلات واردة من الخادم على القاعدة المحلية للمستخدم [ownerId].
///
/// لا يفترض وجود خادم: يأخذ السجل بصيغة JSON نفسها التي يكتبها
/// `sync_outbox` (`DataClass.toJson`)، فيمكن اختباره ومحاكاته بالكامل.
class RemoteApplier {
  RemoteApplier(this.db, this.ownerId, {Clock? clock})
    : _now = clock ?? DateTime.now;

  final AtharDatabase db;
  final String ownerId;
  final Clock _now;

  DateTime _stamp() {
    final t = _now().toUtc();
    return DateTime.utc(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  Future<RemoteOutcome> apply(String entity, Map<String, dynamic> remote) {
    if (!SyncEntity.all.contains(entity)) {
      throw ArgumentError.value(entity, 'entity');
    }
    final id = remote['id'];
    if (id is! String || !isUuidV4(id)) throw ArgumentError.value(id, 'id');
    if (remote['ownerId'] != ownerId) {
      // المحتوى العلمي المعتمد يُقرأ للجميع، ولا يُعدَّل ولا يُدفع من هنا.
      if (SyncEntity.scholarly.contains(entity)) {
        return _applyShared(entity, id, remote);
      }
      // عزل المستخدمين: لا يُكتب سجل مستخدم آخر مهما كان مصدره.
      throw StateError('remote row belongs to another owner');
    }

    return db.transaction(() async {
      final local = await _localJson(entity, id);
      final dirty =
          await (db.select(db.syncOutbox)
                ..where((o) => o.entity.equals(entity) & o.rowId.equals(id)))
              .get()
              .then((r) => r.isNotEmpty);

      if (local == null) {
        await _dropLiveDuplicate(entity, remote);
        await _write(entity, remote);
        return RemoteOutcome.inserted;
      }
      if (local['ownerId'] != ownerId) {
        throw StateError('local row belongs to another owner');
      }

      final winner = resolveConflict(
        local: _stampOf(local),
        remote: _stampOf(remote),
      );
      if (winner == SyncWinner.local) return RemoteOutcome.keptLocal;

      var outcome = RemoteOutcome.replaced;
      if (entity == SyncEntity.notes &&
          dirty &&
          local['deletedAt'] == null &&
          remote['deletedAt'] == null &&
          local['body'] != remote['body']) {
        await _keepLocalNoteCopy(local);
        outcome = RemoteOutcome.keptBothNotes;
      }
      // التغيير المحلي المعلّق لهذا السجل لم يعد صالحًا للدفع: حُسم لصالح
      // الخادم، ونصّه محفوظ في النسخة الثانية إن كان ملاحظة.
      await (db.delete(
        db.syncOutbox,
      )..where((o) => o.entity.equals(entity) & o.rowId.equals(id))).go();
      // سجل حي آخر بالمرجع نفسه (أو النطاق نفسه) يمنع الكتابة بالفهرس الفريد
      // الجزئي، فيُحذف منطقيًا كما في حالة السجل الجديد.
      await _dropLiveDuplicate(entity, remote);
      await _write(entity, remote);
      return outcome;
    });
  }

  Future<RemoteOutcome> _applyShared(
    String entity,
    String id,
    Map<String, dynamic> remote,
  ) => db.transaction(() async {
    final local = await _localJson(entity, id);
    if (local != null && local['ownerId'] == ownerId) {
      throw StateError('local row belongs to another owner');
    }
    if (remote['status'] != 'approved' || remote['deletedAt'] != null) {
      await IsnadSync.removeShared(db, entity, id);
      return RemoteOutcome.sharedWithdrawn;
    }
    if (local != null &&
        resolveConflict(local: _stampOf(local), remote: _stampOf(remote)) ==
            SyncWinner.local) {
      return RemoteOutcome.sharedApproved;
    }
    await IsnadSync.write(db, entity, remote);
    return RemoteOutcome.sharedApproved;
  });

  static SyncStamp _stampOf(Map<String, dynamic> j) => SyncStamp(
    version: j['version'] as int,
    updatedAt: DateTime.fromMillisecondsSinceEpoch(
      j['updatedAt'] as int,
      isUtc: true,
    ),
  );

  Future<Map<String, dynamic>?> _localJson(String entity, String id) async {
    if (SyncEntity.scholarly.contains(entity)) {
      return IsnadSync.localJson(db, entity, id);
    }
    final DataClass? row = switch (entity) {
      SyncEntity.bookmarks => await (db.select(
        db.bookmarks,
      )..where((t) => t.id.equals(id))).getSingleOrNull(),
      SyncEntity.favorites => await (db.select(
        db.favorites,
      )..where((t) => t.id.equals(id))).getSingleOrNull(),
      SyncEntity.notes => await (db.select(
        db.notes,
      )..where((t) => t.id.equals(id))).getSingleOrNull(),
      SyncEntity.readingPositions => await (db.select(
        db.readingPositions,
      )..where((t) => t.id.equals(id))).getSingleOrNull(),
      _ => await (db.select(
        db.userPlans,
      )..where((t) => t.id.equals(id))).getSingleOrNull(),
    };
    return row?.toJson();
  }

  // toCompanion(false): القيم الفارغة تُكتب فارغة. بدونها يُسقط التحديث
  // `deleted_at = NULL` فيبقى السجل الذي أعاده الخادم حيًا محذوفًا محليًا.
  Future<void> _write(String entity, Map<String, dynamic> j) =>
      switch (entity) {
        _ when SyncEntity.scholarly.contains(entity) => IsnadSync.write(
          db,
          entity,
          j,
        ),
        SyncEntity.bookmarks =>
          db
              .into(db.bookmarks)
              .insertOnConflictUpdate(Bookmark.fromJson(j).toCompanion(false)),
        SyncEntity.favorites =>
          db
              .into(db.favorites)
              .insertOnConflictUpdate(Favorite.fromJson(j).toCompanion(false)),
        SyncEntity.notes =>
          db
              .into(db.notes)
              .insertOnConflictUpdate(Note.fromJson(j).toCompanion(false)),
        SyncEntity.readingPositions =>
          db
              .into(db.readingPositions)
              .insertOnConflictUpdate(
                ReadingPosition.fromJson(j).toCompanion(false),
              ),
        _ =>
          db
              .into(db.userPlans)
              .insertOnConflictUpdate(UserPlan.fromJson(j).toCompanion(false)),
      };

  /// سجلات حية محلية بمعرّف غير معرّف السجل الوارد وبالمرجع نفسه (علامة
  /// أُضيفت على جهازين قبل المزامنة، أو سجل أعاده الخادم حيًا): تُحذف منطقيًا
  /// كي يبقى سجل حي واحد، ويُسجل حذفها للدفع. السجل الوارد نفسه لا يُمس.
  Future<void> _dropLiveDuplicate(String entity, Map<String, dynamic> j) async {
    if (j['deletedAt'] != null) return;
    final id = j['id'] as String;
    final t = _stamp();
    switch (entity) {
      case SyncEntity.bookmarks:
        final rows =
            await (db.update(db.bookmarks)..where(
                  (r) =>
                      r.ownerId.equals(ownerId) &
                      r.refType.equals(j['refType'] as String) &
                      r.refKey.equals(j['refKey'] as String) &
                      r.deletedAt.isNull() &
                      r.id.isNotValue(id),
                ))
                .writeReturning(
                  BookmarksCompanion.custom(
                    deletedAt: Variable(t),
                    updatedAt: Variable(t),
                    version: db.bookmarks.version + const Constant(1),
                  ),
                );
        for (final r in rows) {
          await _log(entity, r, r.id, true);
        }
      case SyncEntity.favorites:
        final rows =
            await (db.update(db.favorites)..where(
                  (r) =>
                      r.ownerId.equals(ownerId) &
                      r.refType.equals(j['refType'] as String) &
                      r.refKey.equals(j['refKey'] as String) &
                      r.deletedAt.isNull() &
                      r.id.isNotValue(id),
                ))
                .writeReturning(
                  FavoritesCompanion.custom(
                    deletedAt: Variable(t),
                    updatedAt: Variable(t),
                    version: db.favorites.version + const Constant(1),
                  ),
                );
        for (final r in rows) {
          await _log(entity, r, r.id, true);
        }
      case SyncEntity.readingPositions:
        final rows =
            await (db.update(db.readingPositions)..where(
                  (r) =>
                      r.ownerId.equals(ownerId) &
                      r.scope.equals(j['scope'] as String) &
                      r.deletedAt.isNull() &
                      r.id.isNotValue(id),
                ))
                .writeReturning(
                  ReadingPositionsCompanion.custom(
                    deletedAt: Variable(t),
                    updatedAt: Variable(t),
                    version: db.readingPositions.version + const Constant(1),
                  ),
                );
        for (final r in rows) {
          await _log(entity, r, r.id, true);
        }
    }
  }

  Future<void> _keepLocalNoteCopy(Map<String, dynamic> local) async {
    final t = _stamp();
    final id = newUuidV4();
    final copy = await db
        .into(db.notes)
        .insertReturning(
          NotesCompanion.insert(
            id: id,
            ownerId: ownerId,
            createdAt: t,
            updatedAt: t,
            refType: local['refType'] as String,
            refKey: local['refKey'] as String,
            body: local['body'] as String,
            conflictOf: Value(local['id'] as String),
          ),
        );
    await _log(SyncEntity.notes, copy, id, false);
  }

  Future<void> _log(String entity, DataClass row, String id, bool deleted) => db
      .into(db.syncOutbox)
      .insert(
        SyncOutboxCompanion.insert(
          entity: entity,
          rowId: id,
          ownerId: ownerId,
          op: deleted ? SyncOp.delete : SyncOp.upsert,
          payload: jsonEncode(row.toJson()),
          createdAt: _stamp(),
        ),
      );
}
