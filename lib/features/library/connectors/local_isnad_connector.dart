import '../../../core/router/app_routes.dart';
import '../../isnad/data/isnad_repository.dart';
import '../domain/library_search.dart';
import 'library_connector.dart';

/// بحث في بيانات شجرة الأسانيد الموثقة على الجهاز: المتون والرواة وأقوال
/// النقاد فيهم. كل نتيجة تفتح موضعها في الشجرة، وتعرض حالتها (مسودة أو معتمد).
class LocalIsnadConnector implements LibraryConnector {
  LocalIsnadConnector(this._repo, {this.limit = 30});

  final Future<IsnadRepository> Function() _repo;
  final int limit;

  @override
  String get sourceId => 'local-isnad';

  static DocumentationLevel _level(String status) => status == 'approved'
      ? DocumentationLevel.approved
      : DocumentationLevel.draft;

  @override
  Future<ConnectorOutcome> search(LibraryQuery query) async {
    final q = query.text.trim();
    if (q.isEmpty) return ConnectorOutcome(sourceId, SourceState.empty);
    final repo = await _repo();
    final hits = <LibraryHit>[];
    for (final h in (await repo.searchByMatn(q)).take(limit)) {
      hits.add(
        LibraryHit(
          sourceId: sourceId,
          excerpt: h.matn,
          work: h.title,
          provenance: HitProvenance.userDocumented,
          documentation: _level(h.status),
          material: HitMaterial.hadith,
          route: AppRoutes.isnadHadith(h.id),
        ),
      );
    }
    for (final n in (await repo.searchNarrators(q)).take(limit)) {
      final src = n.sourceId == null ? null : await repo.source(n.sourceId!);
      hits.add(
        LibraryHit(
          sourceId: sourceId,
          excerpt: [n.name, ?n.kunya, ?n.nisba, ?n.bio].join(' — '),
          work: src?.title ?? n.name,
          author: src?.author,
          edition: src?.edition,
          position: [?n.volume, ?n.page].join('/').isEmpty
              ? null
              : [?n.volume, ?n.page].join('/'),
          volume: n.volume,
          page: n.page,
          deathAh: n.deathAh,
          provenance: HitProvenance.userDocumented,
          documentation: _level(n.status),
          material: HitMaterial.narrator,
          route: AppRoutes.isnadNarrator(n.id),
        ),
      );
      for (final c in await repo.criticStatementsOf(n.id)) {
        final cs = await repo.source(c.sourceId);
        hits.add(
          LibraryHit(
            sourceId: sourceId,
            excerpt: '${c.critic}: ${c.statement}',
            work: cs?.title ?? c.critic,
            author: cs?.author,
            edition: cs?.edition,
            position: [?c.volume, ?c.page, ?c.number].join('/').isEmpty
                ? null
                : [?c.volume, ?c.page, ?c.number].join('/'),
            volume: c.volume,
            page: c.page,
            provenance: HitProvenance.transmitted,
            documentation: _level(c.status),
            material: HitMaterial.criticStatement,
            route: AppRoutes.isnadNarrator(n.id),
          ),
        );
      }
    }
    return ConnectorOutcome(
      sourceId,
      hits.isEmpty ? SourceState.empty : SourceState.ok,
      hits: hits,
    );
  }
}
