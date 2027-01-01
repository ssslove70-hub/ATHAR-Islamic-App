import 'package:drift/drift.dart';

import '../../../core/data/user_data.dart';
import '../../../core/database/athar_database.dart';
import '../domain/arabic_normalize.dart';
import '../domain/isnad_chain.dart';

/// كتابة سجلات وحدة الأسانيد الواردة وقراءتها، لمطبّق المزامنة العام
/// (lib/core/sync/remote_applier.dart). لا منطق تعارض هنا؛ هو في المطبّق.
abstract final class IsnadSync {
  static TableInfo<Table, DataClass> _table(AtharDatabase db, String entity) =>
      switch (entity) {
        SyncEntity.scholarlySources => db.scholarlySources,
        SyncEntity.narrators => db.narrators,
        SyncEntity.hadiths => db.hadiths,
        SyncEntity.isnads => db.isnads,
        SyncEntity.madars => db.madars,
        SyncEntity.hadithRelations => db.hadithRelations,
        SyncEntity.criticStatements => db.criticStatements,
        SyncEntity.narratorLinks => db.narratorLinks,
        SyncEntity.ayahHadithLinks => db.ayahHadithLinks,
        SyncEntity.fiqhIssues => db.fiqhIssues,
        SyncEntity.fiqhPositions => db.fiqhPositions,
        SyncEntity.fiqhEvidences => db.fiqhEvidences,
        SyncEntity.fiqhEditorialNotes => db.fiqhEditorialNotes,
        SyncEntity.scholarlyRevisions => db.scholarlyRevisions,
        _ => throw ArgumentError.value(entity, 'entity'),
      } as TableInfo<Table, DataClass>;

  static Future<Map<String, dynamic>?> localJson(
    AtharDatabase db,
    String entity,
    String id,
  ) async {
    final t = _table(db, entity);
    final row = await db
        .customSelect(
          'SELECT * FROM ${t.actualTableName} WHERE id = ?',
          variables: [Variable.withString(id)],
          readsFrom: {t},
        )
        .getSingleOrNull();
    if (row == null) return null;
    return (await t.map(row.data)).toJson();
  }

  // toCompanion(false): الحقول الفارغة تُكتب فارغة (انظر RemoteApplier).
  static Future<void> write(
    AtharDatabase db,
    String entity,
    Map<String, dynamic> j,
  ) async {
    switch (entity) {
      case SyncEntity.scholarlySources:
        await db
            .into(db.scholarlySources)
            .insertOnConflictUpdate(
              ScholarlySource.fromJson(j).toCompanion(false),
            );
      case SyncEntity.narrators:
        await db
            .into(db.narrators)
            .insertOnConflictUpdate(Narrator.fromJson(j).toCompanion(false));
      case SyncEntity.hadiths:
        await db
            .into(db.hadiths)
            .insertOnConflictUpdate(Hadith.fromJson(j).toCompanion(false));
      case SyncEntity.isnads:
        final row = Isnad.fromJson(j);
        decodeChain(row.chain); // يرفض سلسلة تالفة قبل الكتابة.
        await db.into(db.isnads).insertOnConflictUpdate(row.toCompanion(false));
        await rebuildPositions(db, row);
      case SyncEntity.madars:
        await db
            .into(db.madars)
            .insertOnConflictUpdate(Madar.fromJson(j).toCompanion(false));
      case SyncEntity.hadithRelations:
        await db
            .into(db.hadithRelations)
            .insertOnConflictUpdate(
              HadithRelation.fromJson(j).toCompanion(false),
            );
      case SyncEntity.criticStatements:
        await db
            .into(db.criticStatements)
            .insertOnConflictUpdate(
              CriticStatement.fromJson(j).toCompanion(false),
            );
      case SyncEntity.narratorLinks:
        await db
            .into(db.narratorLinks)
            .insertOnConflictUpdate(
              NarratorLink.fromJson(j).toCompanion(false),
            );
      case SyncEntity.ayahHadithLinks:
        await db
            .into(db.ayahHadithLinks)
            .insertOnConflictUpdate(
              AyahHadithLink.fromJson(j).toCompanion(false),
            );
      case SyncEntity.fiqhIssues:
        await db
            .into(db.fiqhIssues)
            .insertOnConflictUpdate(FiqhIssue.fromJson(j).toCompanion(false));
      case SyncEntity.fiqhPositions:
        await db
            .into(db.fiqhPositions)
            .insertOnConflictUpdate(
              FiqhPosition.fromJson(j).toCompanion(false),
            );
      case SyncEntity.fiqhEvidences:
        await db
            .into(db.fiqhEvidences)
            .insertOnConflictUpdate(
              FiqhEvidence.fromJson(j).toCompanion(false),
            );
      case SyncEntity.fiqhEditorialNotes:
        await db
            .into(db.fiqhEditorialNotes)
            .insertOnConflictUpdate(
              FiqhEditorialNote.fromJson(j).toCompanion(false),
            );
      case SyncEntity.scholarlyRevisions:
        await db
            .into(db.scholarlyRevisions)
            .insertOnConflictUpdate(
              ScholarlyRevision.fromJson(j).toCompanion(false),
            );
      default:
        throw ArgumentError.value(entity, 'entity');
    }
  }

  /// نسخة محلية لمحتوى غيره لم يعد معتمدًا (سُحب اعتماده): تُزال من الجهاز.
  /// ليست بيانات هذا المستخدم، فلا حذف منطقي ولا دفع.
  static Future<bool> removeShared(
    AtharDatabase db,
    String entity,
    String id,
  ) async {
    final t = _table(db, entity);
    final n = await db.customUpdate(
      'DELETE FROM ${t.actualTableName} WHERE id = ?',
      variables: [Variable.withString(id)],
      updates: {t},
      updateKind: UpdateKind.delete,
    );
    if (entity == SyncEntity.isnads) {
      await (db.delete(
        db.isnadPositions,
      )..where((p) => p.isnadId.equals(id))).go();
    }
    return n > 0;
  }

  /// يعيد بناء فهرس المواضع لإسناد من [Isnad.chain]. يُستدعى في معاملة
  /// الكتابة نفسها. إسناد محذوف لا مواضع له.
  static Future<void> rebuildPositions(AtharDatabase db, Isnad row) async {
    await (db.delete(
      db.isnadPositions,
    )..where((p) => p.isnadId.equals(row.id))).go();
    if (row.deletedAt != null) return;
    final chain = decodeChain(row.chain);
    await db.batch((b) {
      for (var i = 0; i < chain.length; i++) {
        b.insert(
          db.isnadPositions,
          IsnadPositionsCompanion.insert(
            isnadId: row.id,
            position: i + 1,
            ownerId: row.ownerId,
            narratorId: Value(chain[i].narratorId),
            nameAsWritten: chain[i].name,
            nameNorm: normalizeArabic(chain[i].name),
            form: Value(chain[i].form),
          ),
        );
      }
    });
  }
}
