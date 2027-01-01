import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_scholarly_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../quran/domain/quran_models.dart';
import '../../quran/presentation/surah_reader_screen.dart' show QuranAyahText;
import '../../research_search/data/external_link_launcher.dart';
import '../domain/library_registry.dart';
import '../domain/library_search.dart';
import '../domain/library_source.dart';
import 'library_labels.dart';
import 'library_providers.dart';

/// عوامل التصفية التي تنطبق على نتائج كل مصدر دون دمجها.
class LibraryFilters {
  const LibraryFilters({
    this.categories = const {},
    this.providers = const {},
    this.materials = const {},
    this.documentation = const {},
    this.work = '',
    this.author = '',
    this.edition = '',
    this.maxDeathAh,
  });

  final Set<LibraryCategory> categories;
  final Set<ProviderType> providers;
  final Set<HitMaterial> materials;
  final Set<DocumentationLevel> documentation;
  final String work;
  final String author;
  final String edition;
  final int? maxDeathAh;

  bool sourceAllowed(LibrarySource s) =>
      providers.isEmpty || providers.contains(s.provider);

  bool hitAllowed(LibraryHit h) {
    bool has(String? field, String q) =>
        q.trim().isEmpty || (field ?? '').contains(q.trim());
    return (materials.isEmpty || materials.contains(h.material)) &&
        (documentation.isEmpty || documentation.contains(h.documentation)) &&
        has(h.work, work) &&
        has(h.author, author) &&
        has(h.edition, edition) &&
        (maxDeathAh == null ||
            (h.deathAh != null && h.deathAh! <= maxDeathAh!));
  }

  LibraryFilters copyWith({
    Set<LibraryCategory>? categories,
    Set<ProviderType>? providers,
    Set<HitMaterial>? materials,
    Set<DocumentationLevel>? documentation,
    String? work,
    String? author,
    String? edition,
    int? Function()? maxDeathAh,
  }) => LibraryFilters(
    categories: categories ?? this.categories,
    providers: providers ?? this.providers,
    materials: materials ?? this.materials,
    documentation: documentation ?? this.documentation,
    work: work ?? this.work,
    author: author ?? this.author,
    edition: edition ?? this.edition,
    maxDeathAh: maxDeathAh == null ? this.maxDeathAh : maxDeathAh(),
  );
}

class LibrarySearchScreen extends ConsumerStatefulWidget {
  const LibrarySearchScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<LibrarySearchScreen> createState() =>
      _LibrarySearchScreenState();
}

class _LibrarySearchScreenState extends ConsumerState<LibrarySearchScreen> {
  late final _text = TextEditingController(text: widget.initialQuery);
  var _filters = const LibraryFilters();
  List<ConnectorOutcome>? _results;
  var _busy = false;
  final _selected = <LibraryHit>[];

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final q = _text.text.trim();
    if (q.isEmpty) return;
    setState(() {
      _busy = true;
      _selected.clear();
    });
    final engine = await ref.read(librarySearchEngineProvider.future);
    final out = await engine.search(
      LibraryQuery(q, categories: _filters.categories),
    );
    if (!mounted) return;
    setState(() {
      _results = out;
      _busy = false;
    });
  }

  void _toggle(LibraryHit h) => setState(() {
    _selected.contains(h) ? _selected.remove(h) : _selected.add(h);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visible = [
      for (final o in _results ?? const <ConnectorOutcome>[])
        if (librarySource(o.sourceId) case final s?)
          if (_filters.sourceAllowed(s)) (s, o),
    ];
    return AtharPage(
      title: l10n.libTitle,
      actions: [
        IconButton(
          tooltip: l10n.libRegistry,
          icon: const Icon(Icons.account_tree_outlined),
          onPressed: () => context.push(AppRoutes.libraryRegistry),
        ),
      ],
      body: ListView(
        key: const Key('library-list'),
        padding: const EdgeInsets.all(AtharSpacing.lg),
        children: [
          Text(l10n.libIntro, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AtharSpacing.md),
          TextField(
            key: const Key('library-query'),
            controller: _text,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            maxLength: 200,
            decoration: InputDecoration(
              labelText: l10n.libQuery,
              suffixIcon: IconButton(
                tooltip: l10n.libSearch,
                icon: const Icon(Icons.search),
                onPressed: _search,
              ),
            ),
          ),
          _FiltersPanel(
            filters: _filters,
            onChanged: (f) => setState(() => _filters = f),
          ),
          const SizedBox(height: AtharSpacing.md),
          if (_busy) const Center(child: CircularProgressIndicator()),
          if (_selected.length >= 2)
            Padding(
              padding: const EdgeInsets.only(bottom: AtharSpacing.md),
              child: FilledButton.icon(
                key: const Key('library-compare'),
                icon: const Icon(Icons.compare_arrows),
                label: Text(l10n.libCompare(_selected.length)),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        LibraryComparisonScreen(hits: List.of(_selected)),
                  ),
                ),
              ),
            ),
          if (_results != null && !_busy) ...[
            Text(
              l10n.libSeparateNote,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: AtharSpacing.sm),
            for (final (s, o) in visible)
              _SourceSection(
                source: s,
                outcome: o,
                query: _text.text.trim(),
                hits: [
                  for (final h in o.hits)
                    if (_filters.hitAllowed(h)) h,
                ],
                selected: _selected,
                onToggle: _toggle,
              ),
          ],
        ],
      ),
    );
  }
}

class _FiltersPanel extends StatelessWidget {
  const _FiltersPanel({required this.filters, required this.onChanged});

  final LibraryFilters filters;
  final ValueChanged<LibraryFilters> onChanged;

  Set<T> _flip<T>(Set<T> s, T v) =>
      s.contains(v) ? ({...s}..remove(v)) : {...s, v};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget chips<T>(
      String label,
      List<T> values,
      Set<T> chosen,
      String Function(T) name,
      LibraryFilters Function(Set<T>) apply,
    ) => Padding(
      padding: const EdgeInsets.only(top: AtharSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          Wrap(
            spacing: AtharSpacing.xs,
            children: [
              for (final v in values)
                FilterChip(
                  label: Text(name(v)),
                  selected: chosen.contains(v),
                  onSelected: (_) => onChanged(apply(_flip(chosen, v))),
                ),
            ],
          ),
        ],
      ),
    );
    Widget field(
      String key,
      String label,
      String value,
      LibraryFilters Function(String) apply,
    ) => Padding(
      padding: const EdgeInsets.only(top: AtharSpacing.sm),
      child: TextFormField(
        key: Key('library-filter-$key'),
        initialValue: value,
        decoration: InputDecoration(labelText: label, isDense: true),
        onChanged: (v) => onChanged(apply(v)),
      ),
    );
    return ExpansionTile(
      key: const Key('library-filters'),
      tilePadding: EdgeInsets.zero,
      title: Text(l10n.libFilters),
      children: [
        chips(
          l10n.libFilterScience,
          LibraryCategory.values,
          filters.categories,
          (c) => categoryLabel(l10n, c),
          (s) => filters.copyWith(categories: s),
        ),
        chips(
          l10n.libFilterSourceType,
          ProviderType.values,
          filters.providers,
          (p) => providerLabel(l10n, p),
          (s) => filters.copyWith(providers: s),
        ),
        chips(
          l10n.libFilterMaterial,
          HitMaterial.values,
          filters.materials,
          (m) => materialLabel(l10n, m),
          (s) => filters.copyWith(materials: s),
        ),
        chips(
          l10n.libFilterDocumentation,
          DocumentationLevel.values,
          filters.documentation,
          (d) => documentationLabel(l10n, d),
          (s) => filters.copyWith(documentation: s),
        ),
        field(
          'work',
          l10n.libFilterBook,
          filters.work,
          (v) => filters.copyWith(work: v),
        ),
        field(
          'author',
          l10n.libFilterAuthor,
          filters.author,
          (v) => filters.copyWith(author: v),
        ),
        field(
          'edition',
          l10n.libFilterEdition,
          filters.edition,
          (v) => filters.copyWith(edition: v),
        ),
        field(
          'death',
          l10n.libFilterDeath,
          filters.maxDeathAh?.toString() ?? '',
          (v) => filters.copyWith(maxDeathAh: () => int.tryParse(v.trim())),
        ),
        const SizedBox(height: AtharSpacing.sm),
      ],
    );
  }
}

class _SourceSection extends ConsumerWidget {
  const _SourceSection({
    required this.source,
    required this.outcome,
    required this.query,
    required this.hits,
    required this.selected,
    required this.onToggle,
  });

  final LibrarySource source;
  final ConnectorOutcome outcome;
  final String query;
  final List<LibraryHit> hits;
  final List<LibraryHit> selected;
  final ValueChanged<LibraryHit> onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final link = outcome.link;
    return Padding(
      padding: const EdgeInsets.only(bottom: AtharSpacing.md),
      child: AtharCard(
        semanticLabel: source.name(lang),
        child: Column(
          key: Key('library-source-${source.id}'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // يلتف على الشاشات الضيقة: اسم المصدر ثم حالته.
            Wrap(
              spacing: AtharSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(source.name(lang), style: theme.textTheme.titleMedium),
                Chip(label: Text(stateLabel(l10n, outcome.state))),
              ],
            ),
            Text(
              '${integrationLabel(l10n, source.status)} · ${source.attribution}',
              style: theme.textTheme.bodySmall,
            ),
            if (outcome.state == SourceState.ok && hits.isEmpty)
              Text(l10n.libFilteredOut, style: theme.textTheme.bodySmall),
            for (final h in hits)
              _HitTile(
                hit: h,
                selected: selected.contains(h),
                onToggle: () => onToggle(h),
              ),
            if (link != null)
              Wrap(
                spacing: AtharSpacing.sm,
                children: [
                  TextButton.icon(
                    icon: const Icon(Icons.open_in_new),
                    label: Text(
                      source.searchTemplate != null
                          ? l10n.libOpenSearch
                          : l10n.libOpenSite,
                    ),
                    onPressed: () => openLibraryLink(context, ref, link),
                  ),
                  if (source.searchTemplate == null && query.isNotEmpty)
                    TextButton.icon(
                      icon: const Icon(Icons.copy),
                      label: Text(l10n.libCopyPhrase),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: query));
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.researchCopied)),
                          );
                        }
                      },
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> openLibraryLink(
  BuildContext context,
  WidgetRef ref,
  Uri uri,
) async {
  final l10n = AppLocalizations.of(context);
  final ok = await ref.read(externalLinkLauncherProvider).open(uri);
  if (ok || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(l10n.researchOpenFailed),
      action: SnackBarAction(
        label: l10n.researchCopyLink,
        onPressed: () => Clipboard.setData(ClipboardData(text: uri.toString())),
      ),
    ),
  );
}

/// المقتطف كما هو في مصدره: الآية بخط المصحف، وغيرها بالخط العلمي.
Widget hitExcerpt(LibraryHit h) {
  final key = h.material == HitMaterial.ayah
      ? RegExp(r'^(\d{1,3}):(\d{1,3})$').firstMatch(h.position ?? '')
      : null;
  if (key != null) {
    return QuranAyahText(
      ayah: Ayah(
        surah: int.parse(key[1]!),
        number: int.parse(key[2]!),
        text: h.excerpt,
      ),
    );
  }
  return AtharScholarlyText(
    h.excerpt,
    kind: h.material == HitMaterial.hadith
        ? ContentKind.hadith
        : ContentKind.scholarly,
  );
}

String hitCitation(AppLocalizations l, LibraryHit h) => [
  h.work,
  if (h.author != null) h.author!,
  if (h.edition != null) '${l.libEdition}: ${h.edition}',
  if (h.position != null) '${l.libPosition}: ${h.position}',
].join(' · ');

class _HitTile extends StatelessWidget {
  const _HitTile({
    required this.hit,
    required this.selected,
    required this.onToggle,
  });

  final LibraryHit hit;
  final bool selected;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AtharSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          hitExcerpt(hit),
          Text(hitCitation(l10n, hit), style: theme.textTheme.bodySmall),
          Wrap(
            spacing: AtharSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Chip(label: Text(materialLabel(l10n, hit.material))),
              Chip(label: Text(provenanceLabel(l10n, hit.provenance))),
              Chip(label: Text(documentationLabel(l10n, hit.documentation))),
              if (hit.route != null)
                TextButton(
                  onPressed: () => context.push(hit.route!),
                  child: Text(l10n.libOpenInApp),
                ),
              IconButton(
                tooltip: l10n.libSelectForCompare,
                isSelected: selected,
                icon: const Icon(Icons.check_box_outline_blank),
                selectedIcon: const Icon(Icons.check_box),
                onPressed: onToggle,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// مقارنة جنبًا إلى جنب: لكل مقتطف مصدره وكتابه ومؤلفه وطبعته وجزؤه وصفحته
/// ورابطه. لا تُدمج النصوص ولا يُرجَّح بينها.
class LibraryComparisonScreen extends ConsumerWidget {
  const LibraryComparisonScreen({super.key, required this.hits});

  final List<LibraryHit> hits;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    String cell(String? v) => (v == null || v.isEmpty) ? l10n.libNotStated : v;
    return AtharPage(
      title: l10n.libComparison,
      body: ListView(
        padding: const EdgeInsets.all(AtharSpacing.lg),
        children: [
          Text(l10n.libComparisonNote, style: theme.textTheme.bodySmall),
          for (final h in hits)
            Padding(
              padding: const EdgeInsets.only(top: AtharSpacing.md),
              child: AtharCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      librarySource(h.sourceId)?.name(lang) ?? h.sourceId,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: AtharSpacing.xs),
                    hitExcerpt(h),
                    const Divider(),
                    for (final (k, v) in [
                      (l10n.libBook, h.work),
                      (l10n.libAuthor, cell(h.author)),
                      (l10n.libEdition, cell(h.edition)),
                      (l10n.libVolume, cell(h.volume)),
                      (l10n.libPage, cell(h.page)),
                    ])
                      Text('$k: $v', style: theme.textTheme.bodySmall),
                    Text(
                      '${provenanceLabel(l10n, h.provenance)} · ${documentationLabel(l10n, h.documentation)}',
                      style: theme.textTheme.bodySmall,
                    ),
                    if (h.uri != null)
                      TextButton.icon(
                        icon: const Icon(Icons.open_in_new),
                        label: Text('${l10n.libSourceLink}: ${h.uri!.host}'),
                        onPressed: () => openLibraryLink(context, ref, h.uri!),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
