import 'package:athar/core/sync/outbox_processor.dart';
import 'package:athar/features/review/data/review_gateway.dart';

/// بوابة مراجعة في الذاكرة، تحاكي حكم الخادم بقاعدة واحدة: القرار للمعتمد.
/// بيانات الاختبار تسميات محايدة، لا نصوص شرعية.
class FakeReviewGateway implements ReviewGateway {
  FakeReviewGateway({this.roles = const {}, List<ReviewItem>? items})
    : items = items ?? [];

  Set<ReviewRole> roles;
  final List<ReviewItem> items;
  final decisions = <(String, bool)>[];
  String? refuseWith;
  final revisionRows = <ReviewRevision>[];
  int? failRevisionsFrom;

  @override
  Future<List<ReviewRevision>> revisions({
    required int from,
    required int to,
  }) async {
    if (failRevisionsFrom == from) throw const SyncOffline();
    if (from >= revisionRows.length) return const [];
    return revisionRows.sublist(
      from,
      to + 1 > revisionRows.length ? revisionRows.length : to + 1,
    );
  }

  @override
  Future<Set<ReviewRole>> myRoles() async => roles;

  @override
  Future<List<ReviewItem>> pending() async => List.of(items);

  @override
  Future<void> decide(ReviewItem item, {required bool approve}) async {
    if (refuseWith != null) throw SyncRejected(refuseWith!);
    if (!roles.contains(ReviewRole.approver)) {
      throw const SyncRejected(
        '42501: only an authenticated sharia_approver decides',
      );
    }
    decisions.add((item.id, approve));
    items.removeWhere((i) => i.id == item.id);
  }
}

ReviewItem testItem(String id, {String entity = 'fiqh_issues'}) => ReviewItem(
  entity: entity,
  id: id,
  fields: {
    'id': id,
    'owner_id': 'other',
    'status': 'in_review',
    'title': 'مسألة اختبار $id',
    'source_id': 'src-$id',
    'page': '',
    'volume': null,
  },
);

ReviewRevision testRevision(int i, {String action = 'approve'}) =>
    ReviewRevision(
      id: 'v$i',
      entity: 'fiqh_positions',
      rowId: 'row-$i',
      action: action,
      actor: 'approver',
      createdAt: '2027-01-01T00:00:00Z',
      sourceId: i.isEven ? 'src-$i' : null,
    );
