import 'package:athar/core/database/athar_database.dart';
import 'package:athar/core/router/app_routes.dart';
import 'package:athar/features/isnad/data/isnad_repository.dart';
import 'package:athar/features/library/connectors/fiqh_connector.dart';
import 'package:athar/features/library/domain/library_registry.dart';
import 'package:athar/features/library/domain/library_search.dart';
import 'package:athar/features/library/domain/library_source.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

// بحث حقيقي في قاعدة على الجهاز، ببيانات اختبار محايدة.
void main() {
  late AtharDatabase db;
  late FiqhRepository repo;

  setUp(() {
    db = AtharDatabase(NativeDatabase.memory());
    repo = FiqhRepository(db, 'owner-a');
  });
  tearDown(() => db.close());

  test('fiqh-local is registered as a connected local source', () {
    final s = librarySource('fiqh-local')!;
    expect(s.status, IntegrationStatus.connected);
    expect(s.provider, ProviderType.local);
    expect(s.categories, {LibraryCategory.fiqh});
  });

  test('finds issues and verbatim positions with their citation', () async {
    final src = await repo.addSource(title: 'مصدر اختبار', edition: 'ط2');
    final issue = await repo.addIssue(
      title: 'مسألة اختبار',
      chapter: 'taharah',
    );
    await repo.addPosition(
      issueId: issue.id,
      school: FiqhSchool.maliki,
      position: 'قول اختبار',
      quotedText: 'نص منقول للاختبار',
      citation: Citation(src.id, volume: '3', page: '41'),
    );
    final c = FiqhConnector(() async => repo);

    final byTitle = await c.search(const LibraryQuery('مسألة اختبار'));
    expect(byTitle.state, SourceState.ok);
    expect(byTitle.hits.single.route, AppRoutes.fiqhIssue(issue.id));
    expect(byTitle.hits.single.material, HitMaterial.fiqh);
    expect(byTitle.hits.single.documentation, DocumentationLevel.draft);

    final byQuote = await c.search(const LibraryQuery('منقول للاختبار'));
    final h = byQuote.hits.single;
    expect(h.excerpt, 'نص منقول للاختبار', reason: 'verbatim, not rewritten');
    expect(
      (h.work, h.edition, h.volume, h.page),
      ('مصدر اختبار', 'ط2', '3', '41'),
    );
    expect(h.provenance, HitProvenance.transmitted);
    expect(h.route, AppRoutes.fiqhIssue(issue.id));

    expect(
      (await c.search(const LibraryQuery('لا يوجد'))).state,
      SourceState.empty,
    );
    expect((await c.search(const LibraryQuery('  '))).state, SourceState.empty);
  });
}
