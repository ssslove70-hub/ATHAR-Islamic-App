import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../database/athar_database.dart';

/// أسماء الكيانات في `sync_outbox` وفي المخطط السحابي (supabase/migrations).
abstract final class SyncEntity {
  static const bookmarks = 'bookmarks';
  static const favorites = 'favorites';
  static const notes = 'notes';
  static const readingPositions = 'reading_positions';
  static const userPlans = 'user_plans';

  // شجرة الأسانيد ومداراتها (lib/features/isnad). محتوى علمي يُراجع ويُعتمد
  // على الخادم؛ المعتمد منه يُقرأ لكل مستخدم.
  static const scholarlySources = 'scholarly_sources';
  static const narrators = 'narrators';
  static const hadiths = 'hadiths';
  static const isnads = 'isnads';
  static const madars = 'madars';
  static const hadithRelations = 'hadith_relations';
  static const criticStatements = 'critic_statements';
  static const narratorLinks = 'narrator_links';
  static const ayahHadithLinks = 'ayah_hadith_links';
  static const fiqhIssues = 'fiqh_issues';
  static const fiqhPositions = 'fiqh_positions';
  static const fiqhEvidences = 'fiqh_evidences';
  static const fiqhEditorialNotes = 'fiqh_editorial_notes';
  static const scholarlyRevisions = 'scholarly_revisions';

  static const userData = [
    bookmarks,
    favorites,
    notes,
    readingPositions,
    userPlans,
  ];
  static const scholarly = [
    scholarlySources,
    narrators,
    hadiths,
    isnads,
    madars,
    hadithRelations,
    criticStatements,
    narratorLinks,
    ayahHadithLinks,
    fiqhIssues,
    fiqhPositions,
    fiqhEvidences,
    fiqhEditorialNotes,
    scholarlyRevisions,
  ];
  static const all = [...userData, ...scholarly];
}

abstract final class SyncOp {
  static const upsert = 'upsert';
  static const delete = 'delete';
}

/// نوع المرجع في العلامات والمفضلة والملاحظات، بقيمه في القاعدة.
enum RefType {
  ayah('ayah'),
  hadith('hadith'),
  dhikr('dhikr'),
  bookPage('book_page'),
  fiqhIssue('fiqh_issue');

  const RefType(this.sql);
  final String sql;

  static RefType fromSql(String s) => values.firstWhere((t) => t.sql == s);
}

/// مرجع محتوى: نوع ومفتاح، مثل آية `2:255`.
@immutable
class ContentRef {
  const ContentRef(this.type, this.key);

  final RefType type;
  final String key;

  @override
  bool operator ==(Object other) =>
      other is ContentRef && other.type == type && other.key == key;

  @override
  int get hashCode => Object.hash(type, key);

  @override
  String toString() => '${type.sql}:$key';
}

/// ساعة قابلة للاستبدال في الاختبارات.
typedef Clock = DateTime Function();

/// أساس مشترك: كل تغيير على سجل مستخدم يُكتب مع سجله في `sync_outbox`
/// داخل معاملة واحدة، وكل قراءة مقيّدة بـ[ownerId].
abstract class UserDataRepository {
  UserDataRepository(this.db, this.ownerId, {Clock? clock})
    : now = clock ?? DateTime.now {
    if (ownerId.isEmpty) throw ArgumentError.value(ownerId, 'ownerId');
  }

  final AtharDatabase db;
  final String ownerId;
  final Clock now;

  /// وقت التعديل بدقة الثانية، كما تخزنه القاعدة، كي تتطابق المقارنات بعد
  /// القراءة.
  DateTime stamp() {
    final t = now().toUtc();
    return DateTime.utc(t.year, t.month, t.day, t.hour, t.minute, t.second);
  }

  /// يسجل حالة السجل الكاملة بعد التغيير. يُستدعى داخل معاملة التغيير.
  Future<void> recordChange(
    String entity,
    DataClass row, {
    required String rowId,
    required bool deleted,
  }) => db
      .into(db.syncOutbox)
      .insert(
        SyncOutboxCompanion.insert(
          entity: entity,
          rowId: rowId,
          ownerId: ownerId,
          op: deleted ? SyncOp.delete : SyncOp.upsert,
          payload: jsonEncode(row.toJson()),
          createdAt: stamp(),
        ),
      );
}
