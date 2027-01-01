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
