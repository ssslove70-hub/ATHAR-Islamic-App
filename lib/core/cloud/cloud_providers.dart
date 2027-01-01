import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_providers.dart';
import '../database/database_provider.dart';
import 'cloud_auth.dart';
import 'cloud_sync.dart';

/// المزامنة متاحة فقط مع حساب Supabase مُعد عند البناء.
final cloudSyncProvider = FutureProvider<CloudSync?>((ref) async {
  final auth = await ref.watch(authGatewayProvider.future);
  if (auth is! CloudAuth) return null;
  return CloudSync(ref.watch(atharDatabaseProvider), auth);
}, retry: (_, _) => null);

/// آخر جولة مزامنة. تعمل عند البدء وعند كل تغير للمستخدم وكل [interval]،
/// وبطلب من شاشة الحساب. جولة واحدة في وقت واحد.
class SyncStatus extends Notifier<SyncReport?> {
  static const interval = Duration(minutes: 10);

  Future<SyncReport?>? _running;

  @override
  SyncReport? build() {
    final timer = Timer.periodic(interval, (_) => unawaited(run()));
    ref.onDispose(timer.cancel);
    ref.listen(currentOwnerIdProvider, (_, _) => unawaited(run()));
    return null;
  }

  Future<SyncReport?> run() =>
      _running ??= _run().whenComplete(() => _running = null);

  Future<SyncReport?> _run() async {
    final sync = await ref.read(cloudSyncProvider.future);
    if (sync == null) return null;
    final report = await sync.runOnce();
    if (ref.mounted) state = report;
    return report;
  }
}

final syncStatusProvider = NotifierProvider<SyncStatus, SyncReport?>(
  SyncStatus.new,
);
