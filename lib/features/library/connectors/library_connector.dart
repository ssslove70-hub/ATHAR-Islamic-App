import 'dart:async';

import '../domain/library_registry.dart';
import '../domain/library_search.dart';
import '../domain/library_source.dart';

/// موصل مكتبة واحدة. إضافة مكتبة = موصل جديد ومدخل في السجل، دون تعديل المحرك.
abstract interface class LibraryConnector {
  String get sourceId;
  Future<ConnectorOutcome> search(LibraryQuery query);
}

/// لمكتبة بلا واجهة موثقة: رابط البحث المتحقق منه أو الصفحة الرسمية فقط.
/// لا يجلب شيئًا ولا يتصل بالشبكة.
class ExternalLinkConnector implements LibraryConnector {
  const ExternalLinkConnector(this.source);

  final LibrarySource source;

  @override
  String get sourceId => source.id;

  @override
  Future<ConnectorOutcome> search(LibraryQuery query) async {
    if (source.baseReference == null) {
      return ConnectorOutcome(source.id, SourceState.notLinked);
    }
    return ConnectorOutcome(
      source.id,
      source.status == IntegrationStatus.needsRightsApproval
          ? SourceState.needsRights
          : SourceState.externalOnly,
      link: source.linkFor(query.text),
    );
  }
}

/// يشغّل الموصلات متوازية، لكل منها مهلته واستثناؤه؛ تعطل مصدر لا يوقف غيره.
class LibrarySearchEngine {
  LibrarySearchEngine(
    this.connectors, {
    this.timeout = const Duration(seconds: 12),
  });

  final List<LibraryConnector> connectors;
  final Duration timeout;

  Future<List<ConnectorOutcome>> search(LibraryQuery query) {
    final wanted = [
      for (final c in connectors)
        if (_inScope(c.sourceId, query)) c,
    ];
    return Future.wait([for (final c in wanted) _run(c, query)]);
  }

  static bool _inScope(String id, LibraryQuery q) {
    if (q.categories.isEmpty) return true;
    final s = librarySource(id);
    return s == null || s.categories.any(q.categories.contains);
  }

  Future<ConnectorOutcome> _run(LibraryConnector c, LibraryQuery q) async {
    try {
      return await c.search(q).timeout(timeout);
    } on TimeoutException {
      return ConnectorOutcome(c.sourceId, SourceState.timedOut);
    } on Object catch (e) {
      return ConnectorOutcome(c.sourceId, SourceState.failed, error: '$e');
    }
  }
}

/// موصلات السجل: الموصل المخصص إن وُجد، وإلا رابط خارجي لكل مكتبة لها رابط
/// رسمي متحقق منه. الكتب والأصناف تُعرض بطاقات، لا موصلات.
List<LibraryConnector> connectorsFor(
  List<LibrarySource> registry,
  Map<String, LibraryConnector> dedicated,
) => [
  for (final s in registry)
    if (dedicated[s.id] case final c?)
      c
    else if (s.kind == LibraryEntryKind.library)
      ExternalLinkConnector(s),
];
