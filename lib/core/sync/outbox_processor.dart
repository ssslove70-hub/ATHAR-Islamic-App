import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../data/user_data.dart';
import '../database/athar_database.dart';

/// تغيير واحد بانتظار الدفع.
@immutable
class OutboxEntry {
  const OutboxEntry({
    required this.id,
    required this.entity,
    required this.rowId,
    required this.ownerId,
    required this.op,
    required this.payload,
    required this.attempts,
  });

  final int id;
  final String entity;
  final String rowId;
  final String ownerId;
  final String op;
  final Map<String, dynamic> payload;
  final int attempts;
}

/// طبقة النقل إلى الخادم. لا تنفيذ لها في التطبيق بعد؛ المحوّل الفعلي يأتي
/// مع مشروع Supabase بموافقة المالك.
abstract interface class SyncTransport {
  /// يرمي [SyncOffline] عند غياب الشبكة، و[SyncRejected] عند رفض نهائي،
  /// وأي خطأ آخر يُعد مؤقتًا.
  Future<void> push(OutboxEntry entry);
}

/// لا شبكة: يتوقف الدفع دون احتساب محاولة.
class SyncOffline implements Exception {
  const SyncOffline();
}

/// رفض من الخادم لا تحله الإعادة الفورية (صلاحيات أو بيانات). يبقى السجل
/// ويُعاد بأطول مهلة، فلا يضيع تغيير.
class SyncRejected implements Exception {
  const SyncRejected(this.reason);
  final String reason;

  @override
  String toString() => 'SyncRejected: $reason';
}

@immutable
class OutboxRunResult {
  const OutboxRunResult({
    required this.pushed,
    required this.failed,
    required this.offline,
  });

  final int pushed;
  final int failed;
  final bool offline;
}

/// يدفع سجل التغييرات بالترتيب، مع إعادة محاولة بمهلة متزايدة.
///
/// - السجل يُحذف من `sync_outbox` بعد نجاح دفعه فقط؛ بيانات المستخدم نفسها
///   لا تُمس.
/// - إن فشل سجل لصف ما، تُؤجَّل السجلات اللاحقة للصف نفسه في هذه الجولة كي
///   لا تصل التغييرات بغير ترتيبها.
class OutboxProcessor {
  OutboxProcessor(
    this.db,
    this.transport, {
    Clock? clock,
    this.baseDelay = const Duration(seconds: 30),
    this.maxDelay = const Duration(hours: 1),
  }) : _now = clock ?? DateTime.now;

  final AtharDatabase db;
  final SyncTransport transport;
  final Clock _now;
  final Duration baseDelay;
  final Duration maxDelay;

  /// مهلة المحاولة رقم [attempts] (تبدأ من 1): 30ث، 60ث، 120ث… حتى ساعة.
  Duration backoff(int attempts) {
    final factor = pow(2, max(0, attempts - 1)).toInt();
    final ms = baseDelay.inMilliseconds * factor;
    return ms >= maxDelay.inMilliseconds || ms <= 0
        ? maxDelay
        : Duration(milliseconds: ms);
  }

  Future<int> pendingCount() async {
    final c = db.syncOutbox.id.count();
    return (await (db.selectOnly(
      db.syncOutbox,
    )..addColumns([c])).getSingle()).read(c)!;
  }

  /// جولة واحدة على السجلات المستحقة لـ[ownerId] فقط.
  Future<OutboxRunResult> runOnce(String ownerId, {int limit = 100}) async {
    final now = _now().toUtc();
    final due =
        await (db.select(db.syncOutbox)
              ..where(
                (o) =>
                    o.ownerId.equals(ownerId) &
                    (o.nextAttemptAt.isNull() |
                        o.nextAttemptAt.isSmallerOrEqualValue(now)),
              )
              ..orderBy([(o) => OrderingTerm.asc(o.id)])
              ..limit(limit))
            .get();

    var pushed = 0;
    var failed = 0;
    final blocked = <String>{};
    // سجل أقدم لصف ما ما زال مؤجلًا: لا يُدفع ما بعده قبله.
    final waiting =
        await (db.select(db.syncOutbox)..where(
              (o) =>
                  o.ownerId.equals(ownerId) &
                  o.nextAttemptAt.isBiggerThanValue(now),
            ))
            .get();
    for (final w in waiting) {
      blocked.add('${w.entity}/${w.rowId}');
    }

    for (final row in due) {
      final key = '${row.entity}/${row.rowId}';
      if (blocked.contains(key)) continue;
      final entry = OutboxEntry(
        id: row.id,
        entity: row.entity,
        rowId: row.rowId,
        ownerId: row.ownerId,
        op: row.op,
        payload: jsonDecode(row.payload) as Map<String, dynamic>,
        attempts: row.attempts,
      );
      try {
        await transport.push(entry);
        await (db.delete(
          db.syncOutbox,
        )..where((o) => o.id.equals(row.id))).go();
        pushed++;
      } on SyncOffline {
        return OutboxRunResult(pushed: pushed, failed: failed, offline: true);
      } on Object catch (e) {
        final attempts = row.attempts + 1;
        final delay = e is SyncRejected ? maxDelay : backoff(attempts);
        await (db.update(
          db.syncOutbox,
        )..where((o) => o.id.equals(row.id))).write(
          SyncOutboxCompanion(
            attempts: Value(attempts),
            nextAttemptAt: Value(now.add(delay)),
            lastError: Value(e.toString()),
          ),
        );
        blocked.add(key);
        failed++;
      }
    }
    return OutboxRunResult(pushed: pushed, failed: failed, offline: false);
  }
}
