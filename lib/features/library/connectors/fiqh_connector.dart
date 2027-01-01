import '../../../core/router/app_routes.dart';
import '../../../core/database/athar_database.dart';
import '../../isnad/data/isnad_repository.dart';
import '../domain/library_search.dart';
import 'library_connector.dart';

/// بحث في موسوعة المسائل الفقهية على الجهاز: المسائل وأقوالها بنصها المنقول
/// ومصدرها. كل نتيجة تفتح المسألة، وتعرض حالتها (مسودة أو معتمد). لا حكم.
class FiqhConnector implements LibraryConnector {
  FiqhConnector(this._repo, {this.limit = 30});

  final Future<FiqhRepository> Function() _repo;
  final int limit;

  @override
  String get sourceId => 'fiqh-local';

  static DocumentationLevel _level(String status) => status == 'approved'
      ? DocumentationLevel.approved
      : DocumentationLevel.draft;

  @override
  Future<ConnectorOutcome> search(LibraryQuery query) async {
    final q = query.text.trim();
    if (q.isEmpty) return ConnectorOutcome(sourceId, SourceState.empty);
    final repo = await _repo();
    final hits = <LibraryHit>[];
    for (final i in await repo.issues(query: q, limit: limit)) {
      hits.add(
        LibraryHit(
          sourceId: sourceId,
          excerpt: [i.title, ?i.description].join(' — '),
          work: i.title,
          provenance: HitProvenance.userDocumented,
          documentation: _level(i.status),
          material: HitMaterial.fiqh,
          route: AppRoutes.fiqhIssue(i.id),
        ),
      );
    }
    // مصدر واحد تشترك فيه أقوال كثيرة يُقرأ مرة واحدة.
    final sources = <String, ScholarlySource?>{};
    for (final p in await repo.searchPositions(q, limit: limit)) {
      final src = sources.containsKey(p.sourceId)
          ? sources[p.sourceId]
          : sources[p.sourceId] = await repo.source(p.sourceId);
      final at = [?p.volume, ?p.page].join('/');
      hits.add(
        LibraryHit(
          sourceId: sourceId,
          excerpt: p.quotedText,
          work: src?.title ?? p.position,
          author: src?.author,
          edition: src?.edition,
          position: at.isEmpty ? null : at,
          volume: p.volume,
          page: p.page,
          provenance: HitProvenance.transmitted,
          documentation: _level(p.status),
          material: HitMaterial.fiqh,
          route: AppRoutes.fiqhIssue(p.issueId),
        ),
      );
    }
    return ConnectorOutcome(
      sourceId,
      hits.isEmpty ? SourceState.empty : SourceState.ok,
      hits: hits,
    );
  }
}
