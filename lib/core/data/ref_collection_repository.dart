import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../database/athar_database.dart';
import 'ids.dart';
import 'user_data.dart';

/// عنصر في العلامات أو المفضلة.
@immutable
class RefItem {
  const RefItem({
    required this.id,
    required this.ref,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final ContentRef ref;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// العلامات والمفضلة: مرجع حي واحد لكل مستخدم، والحذف منطقي، وإعادة
/// الإضافة بعد الحذف تنشئ سجلًا جديدًا (فيبقى السجل القديم للمزامنة).
class RefCollectionRepository extends UserDataRepository {
  RefCollectionRepository._(
    super.db,
    super.ownerId,
    this.entity, {
    super.clock,
  });

  factory RefCollectionRepository.bookmarks(
    AtharDatabase db,
    String ownerId, {
    Clock? clock,
  }) => RefCollectionRepository._(
    db,
    ownerId,
    SyncEntity.bookmarks,
    clock: clock,
  );

  factory RefCollectionRepository.favorites(
    AtharDatabase db,
    String ownerId, {
    Clock? clock,
  }) => RefCollectionRepository._(
    db,
    ownerId,
    SyncEntity.favorites,
    clock: clock,
  );

  final String entity;

  bool get _isBookmarks => entity == SyncEntity.bookmarks;

  static void _checkKey(ContentRef ref) {
    if (ref.key.trim().isEmpty || ref.key.length > 200) {
      throw ArgumentError.value(ref.key, 'ref.key');
    }
  }

  /// العناصر الحية لهذا المستخدم، الأحدث أولًا.
  Stream<List<RefItem>> watchAll() => _isBookmarks
      ? (db.select(db.bookmarks)
              ..where((t) => t.ownerId.equals(ownerId) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .watch()
            .map((rows) => rows.map(_fromBookmark).toList())
      : (db.select(db.favorites)
              ..where((t) => t.ownerId.equals(ownerId) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
            .watch()
            .map((rows) => rows.map(_fromFavorite).toList());

  Future<List<RefItem>> all() => watchAll().first;

  Future<bool> contains(ContentRef ref) async => await _live(ref) != null;

  Stream<bool> watchContains(ContentRef ref) =>
      watchAll().map((items) => items.any((i) => i.ref == ref));

  Future<RefItem?> _live(ContentRef ref) async {
    if (_isBookmarks) {
      final r =
          await (db.select(db.bookmarks)..where(
                (t) =>
                    t.ownerId.equals(ownerId) &
                    t.refType.equals(ref.type.sql) &
                    t.refKey.equals(ref.key) &
                    t.deletedAt.isNull(),
              ))
              .getSingleOrNull();
      return r == null ? null : _fromBookmark(r);
    }
    final r =
        await (db.select(db.favorites)..where(
              (t) =>
                  t.ownerId.equals(ownerId) &
                  t.refType.equals(ref.type.sql) &
                  t.refKey.equals(ref.key) &
                  t.deletedAt.isNull(),
            ))
            .getSingleOrNull();
    return r == null ? null : _fromFavorite(r);
  }

  /// يضيف المرجع إن لم يكن موجودًا، ويعيد العنصر الحي في الحالتين.
  Future<RefItem> add(ContentRef ref) {
    _checkKey(ref);
    return db.transaction(() async {
      final existing = await _live(ref);
      if (existing != null) return existing;
      final t = stamp();
      final id = newUuidV4();
      if (_isBookmarks) {
        final row = await db
            .into(db.bookmarks)
            .insertReturning(
              BookmarksCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: t,
                updatedAt: t,
                refType: ref.type.sql,
                refKey: ref.key,
              ),
            );
        await recordChange(entity, row, rowId: id, deleted: false);
        return _fromBookmark(row);
      }
      final row = await db
          .into(db.favorites)
          .insertReturning(
            FavoritesCompanion.insert(
              id: id,
              ownerId: ownerId,
              createdAt: t,
              updatedAt: t,
              refType: ref.type.sql,
              refKey: ref.key,
            ),
          );
      await recordChange(entity, row, rowId: id, deleted: false);
      return _fromFavorite(row);
    });
  }

  /// حذف منطقي. يعيد `false` إن لم يكن المرجع موجودًا.
  Future<bool> remove(ContentRef ref) => db.transaction(() async {
    final existing = await _live(ref);
    if (existing == null) return false;
    final t = stamp();
    if (_isBookmarks) {
      final rows =
          await (db.update(
            db.bookmarks,
          )..where((r) => r.id.equals(existing.id))).writeReturning(
            BookmarksCompanion.custom(
              deletedAt: Variable(t),
              updatedAt: Variable(t),
              version: db.bookmarks.version + const Constant(1),
            ),
          );
      await recordChange(
        entity,
        rows.single,
        rowId: existing.id,
        deleted: true,
      );
    } else {
      final rows =
          await (db.update(
            db.favorites,
          )..where((r) => r.id.equals(existing.id))).writeReturning(
            FavoritesCompanion.custom(
              deletedAt: Variable(t),
              updatedAt: Variable(t),
              version: db.favorites.version + const Constant(1),
            ),
          );
      await recordChange(
        entity,
        rows.single,
        rowId: existing.id,
        deleted: true,
      );
    }
    return true;
  });

  /// يضيف أو يحذف، ويعيد الحالة الجديدة.
  Future<bool> toggle(ContentRef ref) async {
    if (await remove(ref)) return false;
    await add(ref);
    return true;
  }

  static RefItem _fromBookmark(Bookmark r) => RefItem(
    id: r.id,
    ref: ContentRef(RefType.fromSql(r.refType), r.refKey),
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );

  static RefItem _fromFavorite(Favorite r) => RefItem(
    id: r.id,
    ref: ContentRef(RefType.fromSql(r.refType), r.refKey),
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );
}
