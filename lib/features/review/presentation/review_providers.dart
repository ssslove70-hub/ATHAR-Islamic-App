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

/// سجل القرارات صفحة بعد صفحة. يُزال المكرر بالمعرّف، فإن أُضيف قيد جديد
/// بين صفحتين وأزاح ما بعده لم يتكرر شيء.
class ReviewLog {
  const ReviewLog({
    required this.items,
    required this.hasMore,
    this.pageFailed = false,
  });
  final List<ReviewRevision> items;
  final bool hasMore;

  /// تعذرت الصفحة التالية؛ ما حُمّل قبلها يبقى معروضًا.
  final bool pageFailed;
}

class ReviewLogController extends AsyncNotifier<ReviewLog> {
  @override
  Future<ReviewLog> build() => _page(const []);

  Future<ReviewLog> _page(List<ReviewRevision> before) async {
    final g = await ref.read(reviewGatewayProvider.future);
    if (g == null) return const ReviewLog(items: [], hasMore: false);
    final from = before.length;
    final rows = await g.revisions(from: from, to: from + reviewPageSize - 1);
    final seen = {for (final r in before) r.id};
    return ReviewLog(
      items: [...before, ...rows.where((r) => seen.add(r.id))],
      hasMore: rows.length == reviewPageSize,
    );
  }

  bool _loading = false;

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || _loading) return;
    _loading = true;
    try {
      final next = await _page(current.items);
      if (ref.mounted) state = AsyncData(next);
    } on Object {
      if (ref.mounted) {
        state = AsyncData(
          ReviewLog(items: current.items, hasMore: true, pageFailed: true),
        );
      }
    } finally {
      _loading = false;
    }
  }
}

final reviewLogProvider = AsyncNotifierProvider<ReviewLogController, ReviewLog>(
  ReviewLogController.new,
  retry: (_, _) => null,
);
