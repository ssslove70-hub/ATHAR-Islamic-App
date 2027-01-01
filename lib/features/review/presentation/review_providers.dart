import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cloud/cloud_auth.dart';
import '../../../core/cloud/cloud_providers.dart';
import '../../../core/data/data_providers.dart';
import '../../../core/sync/outbox_processor.dart';
import '../../isnad/presentation/isnad_providers.dart';
import '../data/review_gateway.dart';

/// بوابة المراجعة للحساب السحابي المسجل فقط. الضيف وبناء بلا Supabase: null.
final reviewGatewayProvider = FutureProvider<ReviewGateway?>((ref) async {
  final auth = await ref.watch(authGatewayProvider.future);
  await ref.watch(currentOwnerIdProvider.future);
  if (auth is! CloudAuth || auth.currentUser.isGuest) return null;
  return SupabaseReviewGateway(auth.client, auth.currentUser.id);
}, retry: (_, _) => null);

/// أدوار المراجعة. عند تعذر القراءة (دون اتصال) لا يظهر المدخل.
final reviewRolesProvider = FutureProvider<Set<ReviewRole>>((ref) async {
  final g = await ref.watch(reviewGatewayProvider.future);
  if (g == null) return const {};
  try {
    return await g.myRoles();
  } on Object {
    return const {};
  }
}, retry: (_, _) => null);

final reviewQueueProvider = FutureProvider<List<ReviewItem>>((ref) async {
  final g = await ref.watch(reviewGatewayProvider.future);
  if (g == null) return const [];
  return g.pending();
}, retry: (_, _) => null);

/// القرار ثم المزامنة، فيصل المعتمد إلى الجهاز بالمسار القائم.
class ReviewActions {
  ReviewActions(this.gateway, this.sync);

  final ReviewGateway gateway;
  final Future<void> Function() sync;

  /// يعيد null عند النجاح، أو سبب الرفض كما أعاده الخادم.
  Future<String?> decide(ReviewItem item, {required bool approve}) async {
    try {
      await gateway.decide(item, approve: approve);
    } on SyncRejected catch (e) {
      return e.reason;
    } on SyncOffline {
      return 'offline';
    }
    await sync();
    return null;
  }
}

final reviewActionsProvider = FutureProvider<ReviewActions?>((ref) async {
  final g = await ref.watch(reviewGatewayProvider.future);
  if (g == null) return null;
  return ReviewActions(g, () async {
    await ref.read(syncStatusProvider.notifier).run();
    ref.read(isnadRefreshProvider.notifier).bump();
  });
}, retry: (_, _) => null);
