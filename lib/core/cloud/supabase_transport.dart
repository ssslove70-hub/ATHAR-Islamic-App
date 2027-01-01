import 'package:supabase/supabase.dart';

import '../sync/outbox_processor.dart';
import 'cloud_codec.dart';
import 'cloud_errors.dart';

/// دفع سجل التغييرات إلى جداول Supabase عبر PostgREST.
///
/// كل سجل في الـoutbox حالة كاملة للصف (الحذف منطقي: `deleted_at`)، فيُدفع
/// بـupsert على `id`. سياسات RLS والحراس على الخادم هي الحكم: ما ترفضه يصير
/// [SyncRejected] ويبقى في الـoutbox، ولا يُحذف تغيير محلي بسبب رفض.
class SupabaseTransport implements SyncTransport {
  SupabaseTransport(this.client);

  final SupabaseClient client;

  @override
  Future<void> push(OutboxEntry entry) => guardCloud(
    () => client
        .from(entry.entity)
        .upsert(
          CloudCodec.toServer(entry.entity, entry.payload),
          onConflict: 'id',
        ),
  );
}
