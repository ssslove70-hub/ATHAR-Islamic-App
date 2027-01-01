import 'package:flutter/foundation.dart';

import '../../../core/data/user_data.dart';
import '../domain/isnad_chain.dart';
import '../domain/isnad_import_format.dart';
import 'isnad_repository.dart';

@immutable
class ImportResult {
  const ImportResult(this.created);

  /// عدد ما أُنشئ لكل قسم.
  final Map<String, int> created;

  int get total => created.values.fold(0, (a, b) => a + b);
}

/// يكتب ملفًا اجتاز [checkImport] في القاعدة المحلية، في معاملة واحدة.
///
/// - كل سجل يُنشأ مسودة باسم المستخدم الحالي، عبر [IsnadRepository] نفسه،
///   فتنطبق شروطه كلها (العزو، ومدار من رواة الطرق، ...) ويُسجل التغيير
///   في الـoutbox وسجل المراجعات، مع سطر «import» باسم الملف.
/// - الإسناد منقول (`transmitted`) ونصه كما في الملف.
/// - أي خطأ يلغي الاستيراد كله؛ لا يبقى سجل واحد منه.
/// - لا يعتمد شيئًا: المسودات تُراجع وتُصحح، ثم تُرسل للمراجعة على الخادم.
class IsnadImporter {
  IsnadImporter(this.repo);

  final IsnadRepository repo;

  Future<ImportResult> apply(ImportReport report, {String? label}) async {
    if (!report.ok) {
      throw StateError('the import file has errors; nothing was imported');
    }
    final b = report.bundle;
    return repo.db.transaction(() async {
      final ids = <String, Map<String, String>>{
        'source': {},
        'narrator': {},
        'hadith': {},
        'isnad': {},
        'fiqhIssue': {},
        'fiqhPosition': {},
      };
      String id(String kind, Object? ref) {
        final r = ref! as String;
        return r.startsWith(existingPrefix)
            ? r.substring(existingPrefix.length)
            : ids[kind]![r]!;
      }

      String? opt(Map<String, Object?> m, String k) {
        final v = m[k] as String?;
        return v == null || v.trim().isEmpty ? null : v;
      }

      Citation cite(Object? c) {
        final m = c! as Map<String, Object?>;
        return Citation(
          id('source', m['source']),
          volume: opt(m, 'volume'),
          page: opt(m, 'page'),
          number: opt(m, 'number'),
        );
      }

      Future<void> mark(String entity, String rowId) =>
          repo.logImport(entity, rowId, label);

      for (final m in b.sources) {
        final r = await repo.addSource(
          title: m['title']! as String,
          author: opt(m, 'author'),
          edition: opt(m, 'edition'),
          publisher: opt(m, 'publisher'),
        );
        ids['source']![m['ref']! as String] = r.id;
        await mark(SyncEntity.scholarlySources, r.id);
      }
      for (final m in b.narrators) {
        final bio = opt(m, 'bio');
        final r = await repo.addNarrator(
          name: m['name']! as String,
          kunya: opt(m, 'kunya'),
          nisba: opt(m, 'nisba'),
          tabaqa: m['tabaqa'] as int?,
          deathAh: m['deathAh'] as int?,
          bio: bio,
          bioSource: bio == null ? null : cite(m['bioCitation']),
        );
        ids['narrator']![m['ref']! as String] = r.id;
        await mark(SyncEntity.narrators, r.id);
      }
      for (final m in b.hadiths) {
        final r = await repo.addHadith(
          title: m['title']! as String,
          matn: m['matn']! as String,
        );
        ids['hadith']![m['ref']! as String] = r.id;
        await mark(SyncEntity.hadiths, r.id);
      }
      for (final m in b.isnads) {
        final chain = [
          for (final l in (m['chain']! as List).cast<Map<String, Object?>>())
            ChainLink(
              name: l['name']! as String,
              form: opt(l, 'form'),
              narratorId: l['narrator'] == null
                  ? null
                  : id('narrator', l['narrator']),
            ),
        ];
        final r = await repo.addIsnad(
          hadithId: id('hadith', m['hadith']),
          citation: cite(m['citation']),
          rawText: m['rawText']! as String,
          matnText: opt(m, 'matnText'),
          chain: chain,
        );
        ids['isnad']![m['ref']! as String] = r.id;
        await mark(SyncEntity.isnads, r.id);
      }
      for (final m in b.madars) {
        final r = await repo.addMadar(
          hadithId: id('hadith', m['hadith']),
          narratorId: id('narrator', m['narrator']),
          rationale: m['rationale']! as String,
          criticQuote: opt(m, 'criticQuote'),
          citation: cite(m['citation']),
        );
        await mark(SyncEntity.madars, r.id);
      }
      for (final m in b.relations) {
        final r = await repo.addRelation(
          hadithId: id('hadith', m['hadith']),
          relatedHadithId: id('hadith', m['related']),
          kind: m['kind']! as String,
          note: opt(m, 'note'),
          citation: cite(m['citation']),
        );
        await mark(SyncEntity.hadithRelations, r.id);
      }
      for (final m in b.criticStatements) {
        final r = await repo.addCriticStatement(
          narratorId: m['narrator'] == null
              ? null
              : id('narrator', m['narrator']),
          isnadId: m['isnad'] == null ? null : id('isnad', m['isnad']),
          critic: m['critic']! as String,
          statement: m['statement']! as String,
          citation: cite(m['citation']),
        );
        await mark(SyncEntity.criticStatements, r.id);
      }
      for (final m in b.narratorLinks) {
        final r = await repo.addNarratorLink(
          shaykhId: id('narrator', m['shaykh']),
          studentId: id('narrator', m['student']),
          note: opt(m, 'note'),
          citation: cite(m['citation']),
        );
        await mark(SyncEntity.narratorLinks, r.id);
      }
      for (final m in b.ayahHadithLinks) {
        final r = await repo.addAyahHadithLink(
          ayahKey: m['ayah']! as String,
          hadithId: id('hadith', m['hadith']),
          note: opt(m, 'note'),
          citation: cite(m['citation']),
        );
        await mark(SyncEntity.ayahHadithLinks, r.id);
      }
      final fiqh = repo is FiqhRepository
          ? repo as FiqhRepository
          : FiqhRepository(repo.db, repo.ownerId, clock: repo.now);
      for (final m in b.fiqhIssues) {
        final r = await fiqh.addIssue(
          title: m['title']! as String,
          chapter: m['chapter']! as String,
          description: opt(m, 'description'),
          topic: opt(m, 'topic'),
          classification: opt(m, 'classification'),
          keywords: opt(m, 'keywords'),
        );
        ids['fiqhIssue']![m['ref']! as String] = r.id;
        await mark(SyncEntity.fiqhIssues, r.id);
      }
      for (final m in b.fiqhPositions) {
        final r = await fiqh.addPosition(
          issueId: id('fiqhIssue', m['issue']),
          school: opt(m, 'school'),
          scholar: opt(m, 'scholar'),
          position: m['position']! as String,
          quotedText: m['quotedText']! as String,
          internalNote: opt(m, 'internalNote'),
          citation: cite(m['citation']),
        );
        ids['fiqhPosition']![m['ref']! as String] = r.id;
        await mark(SyncEntity.fiqhPositions, r.id);
      }
      for (final m in b.fiqhEvidences) {
        final r = await fiqh.addEvidence(
          issueId: id('fiqhIssue', m['issue']),
          positionId: m['position'] == null
              ? null
              : id('fiqhPosition', m['position']),
          kind: m['kind']! as String,
          ayahKey: m['ayah'] as String?,
          hadithId: m['hadith'] == null ? null : id('hadith', m['hadith']),
          text: m['text']! as String,
          istidlal: opt(m, 'istidlal'),
          notes: opt(m, 'notes'),
          citation: cite(m['citation']),
          takhrij: m['takhrij'] == null ? null : cite(m['takhrij']),
        );
        await mark(SyncEntity.fiqhEvidences, r.id);
      }
      return ImportResult(report.counts);
    });
  }
}
