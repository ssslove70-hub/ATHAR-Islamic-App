import 'dart:async';
import 'dart:io';

import 'package:supabase/supabase.dart';

import '../domain/library_search.dart';
import 'library_connector.dart';

/// رفض الوسيط أو غيابه، بأسباب يفهمها الموصل.
enum RelayFailure { notConfigured, needsKey, needsAccount, offline, rejected }

class RelayException implements Exception {
  const RelayException(this.failure, [this.detail]);
  final RelayFailure failure;
  final String? detail;

  @override
  String toString() =>
      'RelayException(${failure.name}${detail == null ? '' : ': $detail'})';
}

/// واجهة الوسيط، قابلة للاستبدال في الاختبارات.
abstract interface class LibraryRelayClient {
  /// يعيد جسم الاستجابة كما أرسله الوسيط، أو يرمي [RelayException].
  Future<Map<String, Object?>> search(String provider, String query);
}

/// الوسيط عبر دالة Supabase `library-relay` (supabase/functions/library-relay).
/// المفتاح على الخادم وحده؛ التطبيق يرسل العبارة مع جلسة المستخدم فقط.
class SupabaseLibraryRelay implements LibraryRelayClient {
  SupabaseLibraryRelay(this._client);

  final SupabaseClient? _client;

  @override
  Future<Map<String, Object?>> search(String provider, String query) async {
    final client = _client;
    if (client == null) throw const RelayException(RelayFailure.notConfigured);
    if (client.auth.currentSession == null) {
      throw const RelayException(RelayFailure.needsAccount);
    }
    try {
      final res = await client.functions.invoke(
        'library-relay',
        body: {'provider': provider, 'query': query},
      );
      final data = res.data;
      if (data is Map<String, Object?>) return data;
      throw const RelayException(RelayFailure.rejected, 'unexpected body');
    } on FunctionException catch (e) {
      final code = e.details is Map ? (e.details as Map)['code'] : null;
      throw RelayException(switch ((e.status, code)) {
        (401, _) => RelayFailure.needsAccount,
        (_, 'needs_key') => RelayFailure.needsKey,
        (404, _) => RelayFailure.notConfigured,
        _ => RelayFailure.rejected,
      }, '${e.status}');
    } on SocketException {
      throw const RelayException(RelayFailure.offline);
    } on TimeoutException {
      throw const RelayException(RelayFailure.offline);
    } on HandshakeException {
      throw const RelayException(RelayFailure.offline);
    }
  }
}

/// موصل لمزود واجهة موثقة عبر الوسيط (Quran Foundation، Sunnah.com).
/// النصوص تُعرض كما أرسلها المزود، منسوبة إليه، ولا تُحفظ.
class RelayConnector implements LibraryConnector {
  RelayConnector({
    required this.sourceId,
    required this.provider,
    required this.relay,
    required this.work,
  });

  @override
  final String sourceId;

  /// اسم المزود عند الوسيط.
  final String provider;
  final LibraryRelayClient relay;

  /// اسم المصدر كما يظهر لكل نتيجة.
  final String work;

  @override
  Future<ConnectorOutcome> search(LibraryQuery query) async {
    if (query.isEmpty) return ConnectorOutcome(sourceId, SourceState.empty);
    final Map<String, Object?> body;
    try {
      body = await relay.search(provider, query.text.trim());
    } on RelayException catch (e) {
      return ConnectorOutcome(sourceId, switch (e.failure) {
        RelayFailure.notConfigured ||
        RelayFailure.needsKey => SourceState.needsKey,
        RelayFailure.needsAccount => SourceState.needsAccount,
        RelayFailure.offline => SourceState.offline,
        RelayFailure.rejected => SourceState.failed,
      }, error: e.detail);
    }
    final raw = body['hits'];
    if (raw is! List) {
      return ConnectorOutcome(sourceId, SourceState.failed, error: 'no hits');
    }
    final hits = <LibraryHit>[
      for (final h in raw)
        if (h is Map && h['text'] is String && (h['text'] as String).isNotEmpty)
          LibraryHit(
            sourceId: sourceId,
            excerpt: h['text'] as String,
            work: (h['work'] as String?) ?? work,
            position: h['position'] as String?,
            provenance: HitProvenance.transmitted,
            documentation: DocumentationLevel.providerText,
            material: switch (h['type']) {
              'ayah' => MaterialType.ayah,
              'hadith' => MaterialType.hadith,
              _ => MaterialType.other,
            },
            uri: h['url'] is String ? Uri.tryParse(h['url'] as String) : null,
          ),
    ];
    return ConnectorOutcome(
      sourceId,
      hits.isEmpty ? SourceState.empty : SourceState.ok,
      hits: hits,
    );
  }
}
