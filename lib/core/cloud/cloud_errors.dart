import 'dart:async';
import 'dart:io';

import 'package:supabase/supabase.dart';

import '../sync/outbox_processor.dart';

/// يحوّل أخطاء الشبكة والخادم إلى أخطاء المزامنة:
/// - لا اتصال → [SyncOffline]: يتوقف الدفع دون احتساب محاولة.
/// - رفض الخادم (صلاحية أو RLS أو حارس أو قيد) → [SyncRejected]: يبقى السجل
///   ويُعاد بأطول مهلة، ولا يُحذف أي تغيير.
/// - غير ذلك (5xx وغيرها) يمر كما هو، فيُعد مؤقتًا.
Future<T> guardCloud<T>(Future<T> Function() call) async {
  try {
    return await call();
  } on SocketException {
    // يشمل خطأ package:http المغلِّف، فهو ينفّذ SocketException أيضًا.
    throw const SyncOffline();
  } on TimeoutException {
    throw const SyncOffline();
  } on HandshakeException {
    throw const SyncOffline();
  } on PostgrestException catch (e) {
    if (isTransientPostgrest(e.code)) rethrow;
    throw SyncRejected('${e.code}: ${e.message}');
  } on AuthRetryableFetchException {
    throw const SyncOffline();
  } on AuthException catch (e) {
    throw SyncRejected('auth: ${e.message}');
  }
}

/// أخطاء مؤقتة تُعاد بمهلة متزايدة: حالة HTTP 5xx، وأخطاء اتصال PostgREST
/// بالقاعدة (PGRST0xx)، وفئات SQLSTATE المؤقتة (08 اتصال، 40 تعارض معاملات،
/// 53 موارد، 57 إيقاف أو مهلة). غيرها رفض: صلاحية أو RLS أو حارس أو قيد.
bool isTransientPostgrest(String? code) {
  if (code == null || code.isEmpty) return true;
  final http = int.tryParse(code);
  if (http != null && code.length == 3) return http >= 500 || http == 429;
  if (code.startsWith('PGRST0')) return true;
  return const {
    '08',
    '40',
    '53',
    '57',
  }.contains(code.length >= 2 ? code.substring(0, 2) : code);
}
