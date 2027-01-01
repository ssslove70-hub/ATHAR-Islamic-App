import 'package:flutter/foundation.dart';
import 'package:supabase/supabase.dart';

import '../data/user_data.dart';
import '../database/athar_database.dart';
import '../sync/remote_applier.dart';
import 'cloud_codec.dart';
import 'cloud_errors.dart';

@immutable
class PullResult {
  const PullResult({required this.applied, required this.withdrawn});

  /// صفوف مرت على [RemoteApplier] (إدراج أو استبدال أو إبقاء المحلي).
  final int applied;

  /// نسخ محتوى علمي سُحب اعتماده فأُزيلت من الجهاز.
  final int withdrawn;
}

/// يسحب التغييرات من الخادم لكل كيان بترتيب [SyncEntity.all].
///
/// - المؤشر `server_updated_at` يضعه الخادم عند كل كتابة (لا ساعة الجهاز)،
///   ويُحفظ لكل مستخدم وكيان في `user_settings` بعد نجاح تطبيق الصفحة فقط.
/// - كل جولة تبدأ قبل المؤشر بـ[lookback]، فلا تفوت كتابة التُزمت بعد كتابة
///   أحدث منها. التطبيق متكرر بلا أثر (النسخة والوقت يحسمان)، فالتكرار آمن.
/// - RLS تحدد ما يصل: صفوف المستخدم، والمحتوى العلمي المعتمد.
/// - سحب الاعتماد لا يظهر في الجداول لغير صاحبه، فيُسأل عنه الخادم بدالة
///   `scholarly_withdrawn` (معرّفات فقط، لما اعتُمد من قبل).
class SyncPuller {
  SyncPuller(
    this.db,
    this.client, {
    this.pageSize = 500,
    this.lookback = const Duration(minutes: 2),
  });

  final AtharDatabase db;
  final SupabaseClient client;
  final int pageSize;
  final Duration lookback;

  static String cursorKey(String ownerId, String entity) =>
      'sync.cursor.$ownerId.$entity';

  Future<PullResult> pull(String ownerId) async {
    final applier = RemoteApplier(db, ownerId);
    var applied = 0;
    var withdrawn = 0;
    for (final entity in SyncEntity.all) {
      applied += await _pullEntity(applier, ownerId, entity);
    }
    withdrawn = await _pullWithdrawn(applier, ownerId);
    return PullResult(applied: applied, withdrawn: withdrawn);
  }

  Future<int> _pullEntity(
    RemoteApplier applier,
    String ownerId,
    String entity,
  ) async {
    final key = cursorKey(ownerId, entity);
    final saved = await _read(key);
    var after = saved == null
        ? null
        : DateTime.parse(saved).toUtc().subtract(lookback);
    var count = 0;
    while (true) {
      final rows = await guardCloud(() {
        var q = client.from(entity).select();
        if (after != null) {
          q = q.gt(CloudCodec.serverStamp, after.toIso8601String());
        }
        return q
            .order(CloudCodec.serverStamp, ascending: true)
            .order('id', ascending: true)
            .limit(pageSize);
      });
      if (rows.isEmpty) break;
      String? last;
      for (final r in rows) {
        await applier.apply(entity, CloudCodec.fromServer(entity, r));
        last = r[CloudCodec.serverStamp] as String;
        count++;
      }
      after = DateTime.parse(last!).toUtc();
      // المؤشر لا يرجع أبدًا إلى الخلف.
      if (saved == null || after.isAfter(DateTime.parse(saved).toUtc())) {
        await _write(key, after.toIso8601String());
      }
      if (rows.length < pageSize) break;
    }
    return count;
  }

  Future<int> _pullWithdrawn(RemoteApplier applier, String ownerId) async {
    final key = cursorKey(ownerId, 'withdrawn');
    final saved = await _read(key);
    final since = saved == null
        ? DateTime.utc(2000)
        : DateTime.parse(saved).toUtc().subtract(lookback);
    final rows = await guardCloud(
      () => client.rpc<List<dynamic>>(
        'scholarly_withdrawn',
        params: {'since': since.toIso8601String()},
      ),
    );
    var count = 0;
    DateTime? newest;
    for (final r in rows.cast<Map<String, dynamic>>()) {
      final entity = r['entity'] as String;
      if (!SyncEntity.scholarly.contains(entity)) continue;
      final owner = r['owner_id'] as String;
      final at = DateTime.parse(r[CloudCodec.serverStamp] as String).toUtc();
      if (newest == null || at.isAfter(newest)) newest = at;
      // صفوف المستخدم نفسه تصل كاملة من الجدول؛ هذه لغيره فقط.
      if (owner == ownerId) continue;
      final outcome = await applier.apply(entity, {
        'id': r['id'],
        'ownerId': owner,
        'status': r['status'],
        'deletedAt': r['deleted'] == true ? 0 : null,
      });
      if (outcome == RemoteOutcome.sharedWithdrawn) count++;
    }
    if (newest != null &&
        (saved == null || newest.isAfter(DateTime.parse(saved).toUtc()))) {
      await _write(key, newest.toIso8601String());
    }
    return count;
  }

  Future<String?> _read(String key) async => (await (db.select(
    db.userSettings,
  )..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _write(String key, String value) => db
      .into(db.userSettings)
      .insertOnConflictUpdate(
        UserSettingsCompanion.insert(key: key, value: value),
      );
}
