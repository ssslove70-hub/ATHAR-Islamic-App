import 'package:athar/core/data/user_data.dart';
import 'package:athar/features/review/data/review_gateway.dart';
import 'package:athar/features/review/presentation/review_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import 'review_fake.dart';

void main() {
  test('every scholarly table except the revision log is reviewable', () {
    expect(reviewEntities, isNot(contains(SyncEntity.scholarlyRevisions)));
    expect({
      ...reviewEntities,
      SyncEntity.scholarlyRevisions,
    }, SyncEntity.scholarly.toSet());
  });

  test('shown fields are verbatim, without system or empty columns', () {
    final shown = Map.fromEntries(testItem('1').shown);
    expect(shown, {'title': 'مسألة اختبار 1', 'source_id': 'src-1'});
  });

  test('an approved decision syncs; nothing is written locally', () async {
    final g = FakeReviewGateway(
      roles: {ReviewRole.approver},
      items: [testItem('1')],
    );
    var synced = 0;
    final actions = ReviewActions(g, () async => synced++);
    expect(await actions.decide(g.items.first, approve: true), isNull);
    expect(g.decisions, [('1', true)]);
    expect(synced, 1);
  });

  test('a server refusal is returned as is and does not sync', () async {
    final g = FakeReviewGateway(
      roles: {ReviewRole.reviewer},
      items: [testItem('1')],
    );
    var synced = 0;
    final actions = ReviewActions(g, () async => synced++);
    final reason = await actions.decide(g.items.first, approve: true);
    expect(reason, contains('sharia_approver'));
    expect(g.decisions, isEmpty);
    expect(g.items, hasLength(1));
    expect(synced, 0);
  });
}
