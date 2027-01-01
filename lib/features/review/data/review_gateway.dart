import 'package:supabase/supabase.dart';

import '../../../core/cloud/cloud_errors.dart';
import '../../../core/data/user_data.dart';
import '../../../core/sync/outbox_processor.dart';

/// دور المستخدم في المراجعة، كما منحه الخادم في `user_roles`.
enum ReviewRole { reviewer, approver }

/// الجداول العلمية التي تمر بالمراجعة: كل `SyncEntity.scholarly` إلا سجل
/// المراجعات نفسه، فهو يُكتب بالقرار ولا يُراجع.
final reviewEntities = [
  for (final e in SyncEntity.scholarly)
    if (e != SyncEntity.scholarlyRevisions) e,
];

/// أعمدة النظام التي لا تُعرض للمراجع. كل ما عداها يُعرض كما خزّنه كاتبه.
const reviewSystemColumns = {
  'id',
  'owner_id',
  'created_at',
  'updated_at',
  'server_updated_at',
  'version',
  'status',
  'deleted_at',
  'search_text',
};

/// حجم صفحة القراءة من الخادم.
const reviewPageSize = 100;

/// يجلب كل الصفحات بالترتيب: يطلب `[from, to]` متتالية بحجم [pageSize]،
/// ويتوقف عند أول صفحة غير مكتملة (ومنها الفارغة). الخطأ يمر كما هو، فلا
/// تُعاد نتيجة ناقصة.
Future<List<T>> fetchAllPages<T>(
  Future<List<T>> Function(int from, int to) page, {
  int pageSize = reviewPageSize,
}) async {
  final out = <T>[];
  for (var from = 0; ; from += pageSize) {
    final rows = await page(from, from + pageSize - 1);
    out.addAll(rows);
    if (rows.length < pageSize) return out;
  }
}

/// سجل في المراجعة كما أعاده الخادم، دون تعديل.
class ReviewItem {
  const ReviewItem({
    required this.entity,
    required this.id,
    required this.fields,
  });

  final String entity;
  final String id;
  final Map<String, Object?> fields;

  /// الحقول المعروضة: غير الفارغة، بلا أعمدة النظام، بترتيب الخادم.
  Iterable<MapEntry<String, Object?>> get shown => fields.entries.where(
    (e) =>
        !reviewSystemColumns.contains(e.key) &&
        e.value != null &&
        '${e.value}'.isNotEmpty,
  );
}

/// قيد في سجل القرارات والتعديلات (`scholarly_revisions`) كما خزّنه الخادم.
class ReviewRevision {
  const ReviewRevision({
    required this.id,
    required this.entity,
    required this.rowId,
    required this.action,
    required this.actor,
    required this.createdAt,
    this.note,
    this.sourceId,
  });

  factory ReviewRevision.fromRow(Map<String, dynamic> r) => ReviewRevision(
    id: '${r['id']}',
    entity: '${r['entity']}',
    rowId: '${r['row_id']}',
    action: '${r['action']}',
    actor: '${r['owner_id']}',
    createdAt: '${r['created_at']}',
    note: r['note'] as String?,
    sourceId: r['source_id'] as String?,
  );

  final String id;
  final String entity;
  final String rowId;
  final String action;
  final String actor;
  final String createdAt;
  final String? note;
  final String? sourceId;
}

/// المراجعة على الخادم. الخادم هو الحكم: الحارس `guard_scholarly()` وRLS
/// يقرران من يعتمد وماذا، ويسجلان كل قرار. لا تكتب هذه الطبقة أي حالة على
/// الجهاز؛ المعتمد يصل بالمزامنة.
abstract class ReviewGateway {
  Future<Set<ReviewRole>> myRoles();

  /// ما في المراجعة من كتابة غير المستخدم، في كل الجداول العلمية.
  Future<List<ReviewItem>> pending();

  /// قرار المعتمد. يرمي [SyncRejected] بسبب الخادم إن رُفض.
  Future<void> decide(ReviewItem item, {required bool approve});

  /// صفحة من سجل القرارات، الأحدث أولًا. RLS تعرضه للمراجع والمعتمد.
  Future<List<ReviewRevision>> revisions({required int from, required int to});
}

class SupabaseReviewGateway implements ReviewGateway {
  SupabaseReviewGateway(this.client, this.userId);

  final SupabaseClient client;
  final String userId;

  @override
  Future<Set<ReviewRole>> myRoles() => guardCloud(() async {
    final rows = await client
        .from('user_roles')
        .select('role')
        .eq('user_id', userId);
    return {
      for (final r in rows)
        if (r['role'] == 'sharia_reviewer')
          ReviewRole.reviewer
        else if (r['role'] == 'sharia_approver')
          ReviewRole.approver,
    };
  });

  @override
  Future<List<ReviewItem>> pending() => guardCloud(() async {
    final out = <ReviewItem>[];
    for (final entity in reviewEntities) {
      // ترتيب ثابت (updated_at ثم id) كي لا تتداخل الصفحات ولا تفوت سجلات.
      final rows = await fetchAllPages(
        (from, to) => client
            .from(entity)
            .select()
            .eq('status', 'in_review')
            .isFilter('deleted_at', null)
            .neq('owner_id', userId)
            .order('updated_at', ascending: true)
            .order('id', ascending: true)
            .range(from, to),
      );
      for (final r in rows) {
        out.add(
          ReviewItem(entity: entity, id: '${r['id']}', fields: Map.of(r)),
        );
      }
    }
    return out;
  });

  @override
  Future<List<ReviewRevision>> revisions({
    required int from,
    required int to,
  }) => guardCloud(() async {
    final rows = await client
        .from(SyncEntity.scholarlyRevisions)
        .select(
          'id, owner_id, created_at, entity, row_id, action, note, source_id',
        )
        .isFilter('deleted_at', null)
        .order('created_at', ascending: false)
        .order('id', ascending: false)
        .range(from, to);
    return [for (final r in rows) ReviewRevision.fromRow(r)];
  });

  @override
  Future<void> decide(ReviewItem item, {required bool approve}) => guardCloud(
    () async {
      final rows = await client
          .from(item.entity)
          .update({'status': approve ? 'approved' : 'rejected'})
          .eq('id', item.id)
          .eq('status', 'in_review')
          .select('id');
      // RLS تخفي الصف عمن لا يملك القرار، فلا يُحدَّث شيء ولا يُرمى خطأ.
      if (rows.isEmpty) {
        throw const SyncRejected('not decided: no permission or not in review');
      }
    },
  );
}
