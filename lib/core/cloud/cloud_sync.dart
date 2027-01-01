import 'package:flutter/foundation.dart';

import '../database/athar_database.dart';
import '../sync/outbox_processor.dart';
import 'cloud_auth.dart';
import 'supabase_transport.dart';
import 'sync_puller.dart';

enum SyncState { idle, offline, done, signedOut, failed }

@immutable
class SyncReport {
  const SyncReport(
    this.state, {
    this.pushed = 0,
    this.failed = 0,
    this.pulled = 0,
    this.withdrawn = 0,
    this.pending = 0,
    this.error,
  });

  final SyncState state;
  final int pushed;
  final int failed;
  final int pulled;
  final int withdrawn;

  /// ما بقي في الـoutbox بعد الجولة (ينتظر الاتصال أو إعادة المحاولة).
  final int pending;
  final String? error;
}

/// جولة مزامنة واحدة: تجديد الجلسة، ثم الدفع، ثم السحب.
///
/// الدفع أولًا كي لا يغلب سحبٌ قديم تغييرًا محليًا لم يُرسل. دون شبكة تتوقف
/// الجولة ويبقى كل شيء محليًا في الـoutbox حتى الجولة التالية.
class CloudSync {
  CloudSync(this.db, this.auth, {OutboxProcessor? outbox, SyncPuller? puller})
    : outbox = outbox ?? OutboxProcessor(db, SupabaseTransport(auth.client)),
      puller = puller ?? SyncPuller(db, auth.client);

  final AtharDatabase db;
  final CloudAuth auth;
  final OutboxProcessor outbox;
  final SyncPuller puller;

  Future<SyncReport> runOnce() async {
    final user = auth.currentUser;
    if (user.isGuest) return const SyncReport(SyncState.signedOut);
    try {
      await auth.ensureFreshSession();
      var push = await outbox.runOnce(user.id);
      var pushed = push.pushed;
      // جولات متتابعة حتى يفرغ المستحق (100 سجل في الجولة).
      for (var i = 0; i < 50 && !push.offline && push.pushed >= 100; i++) {
        push = await outbox.runOnce(user.id);
        pushed += push.pushed;
      }
      if (push.offline) {
        return SyncReport(
          SyncState.offline,
          pushed: pushed,
          pending: await outbox.pendingCount(),
        );
      }
      final pull = await puller.pull(user.id);
      return SyncReport(
        SyncState.done,
        pushed: pushed,
        failed: push.failed,
        pulled: pull.applied,
        withdrawn: pull.withdrawn,
        pending: await outbox.pendingCount(),
      );
    } on SyncOffline {
      return SyncReport(
        SyncState.offline,
        pending: await outbox.pendingCount(),
      );
    } on Object catch (e) {
      return SyncReport(
        SyncState.failed,
        pending: await outbox.pendingCount(),
        error: '$e',
      );
    }
  }
}
