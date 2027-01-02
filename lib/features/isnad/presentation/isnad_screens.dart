import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/user_data.dart';
import '../../../core/database/athar_database.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_empty_state.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_scholarly_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../library/presentation/library_links.dart';
import '../data/isnad_repository.dart';
import '../domain/isnad_chain.dart';
import '../domain/isnad_graph.dart';
import 'isnad_providers.dart';
import 'isnad_widgets.dart';

Widget _async<T>(AsyncValue<T> v, Widget Function(T) data) => v.when(
  data: data,
  loading: () => const Center(child: CircularProgressIndicator()),
  error: (e, _) => Center(child: Text('$e')),
);

// ===================================================================== الرئيسية
class IsnadHomeScreen extends ConsumerStatefulWidget {
  const IsnadHomeScreen({super.key});

  @override
  ConsumerState<IsnadHomeScreen> createState() => _IsnadHomeState();
}

class _IsnadHomeState extends ConsumerState<IsnadHomeScreen> {
  IsnadSearchMode _mode = IsnadSearchMode.matn;
  String _q = '';
  String? _sourceId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final results = ref.watch(
      isnadSearchProvider((mode: _mode, query: _q, sourceId: _sourceId)),
    );
    return AtharPage(
      title: l10n.isnadTitle,
      actions: [
        PopupMenuButton<String>(
          key: const Key('isnad-add-menu'),
          icon: const Icon(Icons.add_rounded),
          onSelected: (r) => context.push(r),
          itemBuilder: (_) => [
            PopupMenuItem(
              value: AppRoutes.isnadNewHadith,
              child: Text(l10n.isnadAddHadith),
            ),
            PopupMenuItem(
              value: AppRoutes.isnadNewNarrator,
              child: Text(l10n.isnadAddNarrator),
            ),
            PopupMenuItem(
              value: AppRoutes.isnadNewSource,
              child: Text(l10n.isnadAddSource),
            ),
            PopupMenuItem(
              key: const Key('isnad-open-import'),
              value: AppRoutes.isnadImport,
              child: Text(l10n.isnadImportTitle),
            ),
          ],
        ),
      ],
      body: AtharListView(
        children: [
          TextField(
            key: const Key('isnad-search'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: l10n.isnadSearchHint,
            ),
            onChanged: (v) => setState(() => _q = v),
          ),
          const SizedBox(height: AtharSpacing.sm),
          SegmentedButton<IsnadSearchMode>(
            segments: [
              ButtonSegment(
                value: IsnadSearchMode.matn,
                label: Text(l10n.isnadModeMatn),
              ),
              ButtonSegment(
                value: IsnadSearchMode.narrator,
                label: Text(l10n.isnadModeNarrator),
              ),
              ButtonSegment(
                value: IsnadSearchMode.source,
                label: Text(l10n.isnadModeSource),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (s) => setState(() {
              _mode = s.single;
              _sourceId = null;
            }),
          ),
          const SizedBox(height: AtharSpacing.md),
          _async(results, (r) {
            final empty =
                r.hadiths.isEmpty && r.narrators.isEmpty && r.sources.isEmpty;
            if (empty && _q.isEmpty && _mode == IsnadSearchMode.matn) {
              return AtharEmptyState(
                icon: Icons.account_tree_outlined,
                title: l10n.isnadEmptyTitle,
                message: l10n.isnadEmptyMessage,
              );
            }
            if (empty) return Center(child: Text(l10n.isnadNoResults));
            return Column(
              children: [
                for (final s in r.sources)
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text(s.title),
                    subtitle: Text(citationText(l10n, s)),
                    selected: s.id == _sourceId,
                    onTap: () => setState(() => _sourceId = s.id),
                  ),
                for (final n in r.narrators)
                  ListTile(
                    leading: const Icon(Icons.person_outline_rounded),
                    title: Text(n.name),
                    subtitle: Text(
                      [n.kunya, n.nisba].whereType<String>().join(' · '),
                    ),
                    trailing: IsnadBadge(statusLabel(l10n, n.status)),
                    onTap: () => context.push(AppRoutes.isnadNarrator(n.id)),
                  ),
                for (final h in r.hadiths) HadithTile(h),
              ],
            );
          }),
        ],
      ),
    );
  }
}

class HadithTile extends StatelessWidget {
  const HadithTile(this.h, {super.key});

  final Hadith h;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      leading: const Icon(Icons.format_quote_rounded),
      title: Text(h.title),
      subtitle: Text(h.matn, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: IsnadBadge(statusLabel(l10n, h.status)),
      onTap: () => context.push(AppRoutes.isnadHadith(h.id)),
    );
  }
}

// ======================================================================= الحديث
class HadithScreen extends ConsumerWidget {
  const HadithScreen({super.key, required this.hadithId});

  final String hadithId;

  /// يرسل الحديث ومعه ما يتوقف عليه عرضه عند غير صاحبه: طرقه ومداراته
  /// وعلاقاته، والرواة والمصادر التي تستشهد بها. القارئ لا يرى إلا المعتمد،
  /// فلو بقيت هذه مسودات لوصل الحديث المعتمد بلا أسانيد ولا أسماء. ما أُرسل
  /// أو اعتُمد من قبل، وما يملكه غيره، لا يُمس؛ ولكل عنصر قراره في المراجعة.
  Future<void> _submit(WidgetRef ref, HadithView v) async {
    final r = await ref.read(isnadRepositoryProvider.future);
    bool draft(String owner, String status) =>
        owner == r.ownerId &&
        (status == ScholarlyStatus.draft || status == ScholarlyStatus.rejected);
    await r.submitForReview(SyncEntity.hadiths, v.hadith.id);
    for (final i in v.isnads) {
      if (draft(i.ownerId, i.status)) {
        await r.submitForReview(SyncEntity.isnads, i.id);
      }
    }
    for (final m in v.madars) {
      if (draft(m.ownerId, m.status)) {
        await r.submitForReview(SyncEntity.madars, m.id);
      }
    }
    for (final x in v.relations) {
      if (draft(x.ownerId, x.status)) {
        await r.submitForReview(SyncEntity.hadithRelations, x.id);
      }
    }
    for (final n in v.narrators.values) {
      if (draft(n.ownerId, n.status)) {
        await r.submitForReview(SyncEntity.narrators, n.id);
      }
    }
    for (final s in v.sources.values) {
      if (draft(s.ownerId, s.status)) {
        await r.submitForReview(SyncEntity.scholarlySources, s.id);
      }
    }
    ref.read(isnadRefreshProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(hadithViewProvider(hadithId));
    return DefaultTabController(
      length: 3,
      child: AtharPage(
        title: v.value?.hadith.title ?? l10n.isnadTitle,
        actions: [
          IconButton(
            key: const Key('hadith-library'),
            tooltip: l10n.libHadithLinks,
            icon: const Icon(Icons.local_library_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HadithLibraryScreen(hadithId: hadithId),
              ),
            ),
          ),
          if (v.value?.isMine ?? false) ...[
            IconButton(
              tooltip: l10n.isnadAddIsnad,
              icon: const Icon(Icons.add_road_rounded),
              onPressed: () => context.push(AppRoutes.isnadAddIsnad(hadithId)),
            ),
            IconButton(
              tooltip: l10n.isnadAddMadar,
              icon: const Icon(Icons.hub_outlined),
              onPressed: () => context.push(AppRoutes.isnadAddMadar(hadithId)),
            ),
            if (v.value!.hadith.status == ScholarlyStatus.draft ||
                v.value!.hadith.status == ScholarlyStatus.rejected)
              IconButton(
                key: const Key('hadith-submit'),
                tooltip: l10n.isnadSubmit,
                icon: const Icon(Icons.send_outlined),
                onPressed: () => _submit(ref, v.value!),
              ),
          ],
        ],
        body: _async(v, (view) {
          if (view == null) return Center(child: Text(l10n.isnadNotFound));
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AtharSpacing.lg),
                child: AtharCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AtharScholarlyText(
                        view.hadith.matn,
                        kind: ContentKind.hadith,
                      ),
                      const SizedBox(height: AtharSpacing.sm),
                      IsnadBadge(statusLabel(l10n, view.hadith.status)),
                    ],
                  ),
                ),
              ),
              TabBar(
                tabs: [
                  Tab(text: l10n.isnadTabRoutes),
                  Tab(text: l10n.isnadTabNetwork),
                  Tab(text: l10n.isnadTabMadar),
                ],
              ),
              Expanded(
                child: TabBarView(
                  children: [
                    _RoutesTab(view),
                    _NetworkTab(view),
                    _MadarTab(view),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _ChainList extends StatelessWidget {
  const _ChainList(this.chain);

  final List<ChainLink> chain;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (var i = 0; i < chain.length; i++)
          ListTile(
            dense: true,
            leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
            title: Text(chain[i].name),
            subtitle: Text(
              [
                chain[i].form,
                if (chain[i].narratorId == null) l10n.isnadUnlinked,
              ].whereType<String>().join(' · '),
            ),
            trailing: chain[i].narratorId == null
                ? null
                : const Icon(Icons.chevron_left_rounded),
            onTap: chain[i].narratorId == null
                ? null
                : () => context.push(
                    AppRoutes.isnadNarrator(chain[i].narratorId!),
                  ),
          ),
      ],
    );
  }
}

class _RoutesTab extends ConsumerStatefulWidget {
  const _RoutesTab(this.view);

  final HadithView view;

  @override
  ConsumerState<_RoutesTab> createState() => _RoutesTabState();
}

class _RoutesTabState extends ConsumerState<_RoutesTab> {
  final _selected = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = widget.view;
    if (v.isnads.isEmpty) return Center(child: Text(l10n.isnadNone));
    final sharedKeys = _selected.length < 2
        ? const <String>{}
        : _selected
              .map(
                (id) => v.graph
                    .keysOf(id)
                    .where((k) => !k.startsWith('u:'))
                    .toSet(),
              )
              .reduce((a, b) => a.intersection(b));
    return ListView(
      padding: const EdgeInsets.all(AtharSpacing.lg),
      children: [
        for (final (n, i) in v.isnads.indexed)
          AtharCard(
            child: ExpansionTile(
              key: Key('isnad-route-${i.id}'),
              leading: Checkbox(
                semanticLabel: l10n.isnadSelectRoute(n + 1),
                value: _selected.contains(i.id),
                onChanged: (c) => setState(
                  () => c! ? _selected.add(i.id) : _selected.remove(i.id),
                ),
              ),
              title: Text(l10n.isnadRouteN(n + 1)),
              subtitle: Text(
                citationText(
                  l10n,
                  v.sources[i.sourceId],
                  volume: i.volume,
                  page: i.page,
                  number: i.number,
                ),
              ),
              childrenPadding: const EdgeInsets.all(AtharSpacing.md),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.isnadRawText,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                AtharScholarlyText(i.rawText, kind: ContentKind.hadith),
                Wrap(
                  spacing: AtharSpacing.sm,
                  children: [
                    IsnadBadge(provenanceLabel(l10n, i.provenance)),
                    IsnadBadge(statusLabel(l10n, i.status)),
                  ],
                ),
                _ChainList(decodeChain(i.chain)),
                if (i.matnText != null) ...[
                  Text(
                    l10n.isnadRouteMatn,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                  AtharScholarlyText(i.matnText!, kind: ContentKind.hadith),
                ],
              ],
            ),
          ),
        if (_selected.length > 1) ...[
          IsnadSubheader(l10n.isnadSelectedShared),
          Wrap(
            spacing: AtharSpacing.sm,
            children: [
              for (final k in sharedKeys)
                ActionChip(
                  label: Text(v.nameOf(k)),
                  onPressed: () => context.push(AppRoutes.isnadNarrator(k)),
                ),
              if (sharedKeys.isEmpty) Text(l10n.isnadNone),
            ],
          ),
        ],
      ],
    );
  }
}

class _NetworkTab extends StatelessWidget {
  const _NetworkTab(this.view);

  final HadithView view;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final g = view.graph;
    final conv = {for (final n in g.convergencePoints) n.key};
    final cs = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AtharSpacing.lg),
      children: [
        Text(
          l10n.isnadNetworkNote,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        for (final e in g.layers.entries) ...[
          IsnadSubheader(l10n.isnadLevel(e.key)),
          Wrap(
            spacing: AtharSpacing.sm,
            runSpacing: AtharSpacing.sm,
            children: [
              for (final n in e.value)
                ActionChip(
                  key: Key('isnad-node-${n.key}'),
                  avatar: Text('${n.routes.length}'),
                  backgroundColor: conv.contains(n.key)
                      ? cs.tertiaryContainer
                      : null,
                  label: Text(view.nameOf(n.key)),
                  onPressed: n.isLinked
                      ? () => context.push(AppRoutes.isnadNarrator(n.key))
                      : null,
                ),
            ],
          ),
        ],
        IsnadSubheader(l10n.isnadShared),
        _names(context, view, g.shared),
        IsnadSubheader(l10n.isnadConvergence),
        _names(context, view, g.convergencePoints),
      ],
    );
  }
}

Widget _names(BuildContext context, HadithView v, List<NarratorNode> nodes) {
  final l10n = AppLocalizations.of(context);
  if (nodes.isEmpty) return Text(l10n.isnadNone);
  return Wrap(
    spacing: AtharSpacing.sm,
    children: [for (final n in nodes) Chip(label: Text(v.nameOf(n.key)))],
  );
}

class _MadarTab extends StatefulWidget {
  const _MadarTab(this.view);

  final HadithView view;

  @override
  State<_MadarTab> createState() => _MadarTabState();
}

class _MadarTabState extends State<_MadarTab> {
  String? _focus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final v = widget.view;
    final g = v.graph;
    final candidates = g.madarCandidates;
    final focus =
        _focus ??
        v.madars.firstOrNull?.narratorId ??
        candidates.firstOrNull?.node.key;
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AtharSpacing.lg),
      children: [
        Text(l10n.isnadNoGradeNote, style: t.bodySmall),
        IsnadSubheader(l10n.isnadMadarDocumented),
        if (v.madars.isEmpty) Text(l10n.isnadNone),
        for (final m in v.madars)
          AtharCard(
            child: ListTile(
              selected: focus == m.narratorId,
              onTap: () => setState(() => _focus = m.narratorId),
              title: Text(v.nameOf(m.narratorId)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l10n.isnadRationale}: ${m.rationale}'),
                  if (m.criticQuote != null) AtharScholarlyText(m.criticQuote!),
                  Text(
                    citationText(
                      l10n,
                      v.sources[m.sourceId],
                      volume: m.volume,
                      page: m.page,
                    ),
                  ),
                  IsnadBadge(statusLabel(l10n, m.status)),
                ],
              ),
            ),
          ),
        IsnadSubheader(l10n.isnadMadarCandidates),
        if (candidates.isEmpty) Text(l10n.isnadNone),
        for (final c in candidates)
          ListTile(
            key: Key('isnad-candidate-${c.node.key}'),
            selected: focus == c.node.key,
            onTap: () => setState(() => _focus = c.node.key),
            title: Text(v.nameOf(c.node.key)),
            subtitle: Text(
              l10n.isnadCandidateStats(c.routeCount, c.studentCount),
            ),
            trailing: IsnadBadge(l10n.isnadAutomatedBadge, warn: true),
          ),
        if (focus != null) ...[
          IsnadSubheader('${l10n.isnadBranches}: ${v.nameOf(focus)}'),
          for (final b in g.branchesFrom(focus))
            AtharCard(
              child: ExpansionTile(
                title: Text(v.nameOf(b.student.key)),
                subtitle: Text(l10n.isnadBranchRoutes(b.routes.length)),
                children: [
                  for (final r in b.routes)
                    ListTile(
                      title: Text(
                        l10n.isnadRouteN(
                          v.isnads.indexWhere((i) => i.id == r.isnadId) + 1,
                        ),
                      ),
                      subtitle: r.matn == null
                          ? null
                          : AtharScholarlyText(
                              r.matn!,
                              kind: ContentKind.hadith,
                            ),
                    ),
                ],
              ),
            ),
        ],
        IsnadSubheader(l10n.isnadMutabaat),
        ..._suggested(l10n, v, [
          for (final i in v.isnads)
            for (final (r, n) in g.mutabaatOf(i.id))
              '${l10n.isnadRouteN(_n(v, i.id))} ↔ ${l10n.isnadRouteN(_n(v, r.isnadId))} · ${v.nameOf(n.key)}',
        ]),
        IsnadSubheader(l10n.isnadShawahid),
        ..._suggested(l10n, v, [
          for (final i in v.isnads)
            for (final r in g.shahidCandidatesOf(i.id))
              '${l10n.isnadRouteN(_n(v, i.id))} ↔ ${l10n.isnadRouteN(_n(v, r.isnadId))}',
        ]),
        IsnadSubheader(l10n.isnadRelations),
        if (v.relations.isEmpty) Text(l10n.isnadNone),
        for (final r in v.relations)
          ListTile(
            title: Text(
              r.kind == 'shahid' ? l10n.isnadShawahid : l10n.isnadMutabaat,
            ),
            subtitle: Text(r.note ?? ''),
            trailing: IsnadBadge(statusLabel(l10n, r.status)),
          ),
      ],
    );
  }

  static int _n(HadithView v, String id) =>
      v.isnads.indexWhere((i) => i.id == id) + 1;

  static List<Widget> _suggested(
    AppLocalizations l10n,
    HadithView v,
    List<String> lines,
  ) => [
    if (lines.isEmpty) Text(l10n.isnadNone),
    for (final s in {...lines})
      ListTile(
        dense: true,
        title: Text(s),
        trailing: IsnadBadge(l10n.isnadAutomatedBadge, warn: true),
      ),
  ];
}

// ======================================================================= الراوي
class NarratorScreen extends ConsumerWidget {
  const NarratorScreen({super.key, required this.narratorId});

  final String narratorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(narratorViewProvider(narratorId));
    return AtharPage(
      title: v.value?.narrator.name ?? l10n.isnadModeNarrator,
      body: _async(v, (view) {
        if (view == null) return Center(child: Text(l10n.isnadNotFound));
        final n = view.narrator;
        final facts = <String>[
          if (n.kunya != null) '${l10n.isnadKunya}: ${n.kunya}',
          if (n.nisba != null) '${l10n.isnadNisba}: ${n.nisba}',
          if (n.tabaqa != null) '${l10n.isnadTabaqa}: ${n.tabaqa}',
          if (n.deathAh != null) '${l10n.isnadDeathAh}: ${n.deathAh}',
        ];
        return AtharListView(
          children: [
            AtharCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.name, style: Theme.of(context).textTheme.titleLarge),
                  for (final f in facts) Text(f),
                  IsnadBadge(statusLabel(l10n, n.status)),
                  if (n.mergedInto != null) ...[
                    Text(l10n.isnadMergedInto),
                    TextButton(
                      onPressed: () =>
                          context.push(AppRoutes.isnadNarrator(n.mergedInto!)),
                      child: Text(l10n.isnadOpenNarrator),
                    ),
                  ],
                ],
              ),
            ),
            if (n.bio != null) ...[
              IsnadSubheader(l10n.isnadBio),
              AtharScholarlyText(n.bio!),
              Text(
                citationText(l10n, view.source, volume: n.volume, page: n.page),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            IsnadSubheader(l10n.isnadShaykhs),
            _people(context, view.shaykhs, pairWith: (s) => (n.id, s.id)),
            IsnadSubheader(l10n.isnadStudents),
            _people(context, view.students, pairWith: (s) => (s.id, n.id)),
            IsnadSubheader(l10n.isnadHadithsAsNarrator),
            ..._hadiths(l10n, view.hadiths),
            IsnadSubheader(l10n.isnadHadithsAsSahabi),
            ..._hadiths(l10n, view.asSahabi),
            IsnadSubheader(l10n.isnadHadithsAsMadar),
            ..._hadiths(l10n, view.asMadar),
          ],
        );
      }),
    );
  }

  static List<Widget> _hadiths(AppLocalizations l10n, List<Hadith> hs) => [
    if (hs.isEmpty) Text(l10n.isnadNone),
    for (final h in hs) HadithTile(h),
  ];

  Widget _people(
    BuildContext context,
    List<Narrator> people, {
    required (String, String) Function(Narrator) pairWith,
  }) {
    final l10n = AppLocalizations.of(context);
    if (people.isEmpty) return Text(l10n.isnadNone);
    return Wrap(
      spacing: AtharSpacing.sm,
      children: [
        for (final p in people)
          ActionChip(
            key: Key('isnad-person-${p.id}'),
            label: Text(p.name),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => _PairSheet(p, pairWith(p)),
            ),
          ),
      ],
    );
  }
}

class _PairSheet extends ConsumerWidget {
  const _PairSheet(this.person, this.pair);

  final Narrator person;
  final (String, String) pair;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final hs = ref.watch(pairHadithsProvider(pair));
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(AtharSpacing.lg),
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline_rounded),
            title: Text(l10n.isnadOpenNarrator),
            subtitle: Text(person.name),
            onTap: () {
              Navigator.of(context).pop();
              context.push(AppRoutes.isnadNarrator(person.id));
            },
          ),
          IsnadSubheader(l10n.isnadPairHadiths),
          _async(
            hs,
            (list) => Column(children: NarratorScreen._hadiths(l10n, list)),
          ),
        ],
      ),
    );
  }
}
