import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/data_providers.dart';
import '../../../core/database/athar_database.dart';
import '../../../core/database/database_provider.dart';
import '../data/isnad_repository.dart';
import '../domain/isnad_chain.dart';
import '../domain/isnad_graph.dart';

final isnadRepositoryProvider = FutureProvider<IsnadRepository>(
  (ref) async => IsnadRepository(
    ref.watch(atharDatabaseProvider),
    await ref.watch(currentOwnerIdProvider.future),
  ),
  retry: (_, _) => null,
);

/// يُزاد بعد كل حفظ فتُعاد قراءة الشاشات المعروضة.
class IsnadRefresh extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final isnadRefreshProvider = NotifierProvider<IsnadRefresh, int>(
  IsnadRefresh.new,
);

enum IsnadSearchMode { matn, narrator, source }

typedef IsnadSearch = ({IsnadSearchMode mode, String query, String? sourceId});

typedef IsnadResults = ({
  List<Hadith> hadiths,
  List<Narrator> narrators,
  List<ScholarlySource> sources,
});

final isnadSearchProvider = FutureProvider.family<IsnadResults, IsnadSearch>((
  ref,
  s,
) async {
  ref.watch(isnadRefreshProvider);
  final r = await ref.watch(isnadRepositoryProvider.future);
  final q = s.query.trim();
  switch (s.mode) {
    case IsnadSearchMode.matn:
      return (
        hadiths: q.isEmpty ? await r.allHadiths() : await r.searchByMatn(q),
        narrators: const <Narrator>[],
        sources: const <ScholarlySource>[],
      );
    case IsnadSearchMode.narrator:
      return (
        hadiths: const <Hadith>[],
        narrators: await r.searchNarrators(q),
        sources: const <ScholarlySource>[],
      );
    case IsnadSearchMode.source:
      return (
        hadiths: s.sourceId == null
            ? const <Hadith>[]
            : await r.hadithsOfSource(s.sourceId!),
        narrators: const <Narrator>[],
        sources: await r.sources(q),
      );
  }
}, retry: (_, _) => null);

/// كل ما تعرضه صفحة حديث.
class HadithView {
  HadithView({
    required this.hadith,
    required this.isnads,
    required this.graph,
    required this.narrators,
    required this.sources,
    required this.madars,
    required this.relations,
    required this.ownerId,
  });

  final Hadith hadith;
  final List<Isnad> isnads;
  final IsnadGraph graph;
  final Map<String, Narrator> narrators;
  final Map<String, ScholarlySource> sources;
  final List<Madar> madars;
  final List<HadithRelation> relations;
  final String ownerId;

  bool get isMine => hadith.ownerId == ownerId;

  /// اسم العقدة للعرض: اسم الهوية المحررة، أو الاسم كما كُتب.
  String nameOf(String key) =>
      narrators[key]?.name ?? graph.nodes[key]?.names.first ?? key;
}

final hadithViewProvider = FutureProvider.family<HadithView?, String>((
  ref,
  id,
) async {
  ref.watch(isnadRefreshProvider);
  final r = await ref.watch(isnadRepositoryProvider.future);
  final h = await r.hadith(id);
  if (h == null) return null;
  final isnads = await r.isnadsOf(id);
  final graph = IsnadGraph([
    for (final i in isnads)
      IsnadRoute(i.id, decodeChain(i.chain), matn: i.matnText),
  ]);
  final narrators = <String, Narrator>{};
  for (final k in graph.nodes.keys.where((k) => !k.startsWith('u:'))) {
    final n = await r.narrator(k);
    if (n != null) narrators[k] = n;
  }
  final madars = await r.madarsOf(id);
  for (final m in madars) {
    narrators[m.narratorId] ??= (await r.narrator(m.narratorId))!;
  }
  final sources = <String, ScholarlySource>{};
  for (final sid in {
    ...isnads.map((i) => i.sourceId),
    ...madars.map((m) => m.sourceId),
  }) {
    final s = await r.source(sid);
    if (s != null) sources[sid] = s;
  }
  return HadithView(
    hadith: h,
    isnads: isnads,
    graph: graph,
    narrators: narrators,
    sources: sources,
    madars: madars,
    relations: await r.relationsOf(id),
    ownerId: r.ownerId,
  );
}, retry: (_, _) => null);

class NarratorView {
  NarratorView({
    required this.narrator,
    required this.source,
    required this.shaykhs,
    required this.students,
    required this.hadiths,
    required this.asSahabi,
    required this.asMadar,
  });

  final Narrator narrator;
  final ScholarlySource? source;
  final List<Narrator> shaykhs;
  final List<Narrator> students;
  final List<Hadith> hadiths;
  final List<Hadith> asSahabi;
  final List<Hadith> asMadar;
}

final narratorViewProvider = FutureProvider.family<NarratorView?, String>((
  ref,
  id,
) async {
  ref.watch(isnadRefreshProvider);
  final r = await ref.watch(isnadRepositoryProvider.future);
  final n = await r.narrator(id);
  if (n == null) return null;
  final links = await r.linksOf(id);
  return NarratorView(
    narrator: n,
    source: n.sourceId == null ? null : await r.source(n.sourceId!),
    shaykhs: links.shaykhs,
    students: links.students,
    hadiths: await r.hadithsOfNarrator(id),
    asSahabi: await r.hadithsOfSahabi(id),
    asMadar: await r.hadithsOfMadar(id),
  );
}, retry: (_, _) => null);

final pairHadithsProvider =
    FutureProvider.family<List<Hadith>, (String, String)>((ref, p) async {
      ref.watch(isnadRefreshProvider);
      final r = await ref.watch(isnadRepositoryProvider.future);
      return r.hadithsOfPair(p.$1, p.$2);
    }, retry: (_, _) => null);

/// مستودع موسوعة المسائل الفقهية (على القاعدة والمالك أنفسهما).
final fiqhRepositoryProvider = FutureProvider<FiqhRepository>(
  (ref) async => FiqhRepository(
    ref.watch(atharDatabaseProvider),
    await ref.watch(currentOwnerIdProvider.future),
  ),
  retry: (_, _) => null,
);
