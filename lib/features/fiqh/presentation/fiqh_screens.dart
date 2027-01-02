import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/data/data_providers.dart';
import '../../../core/data/user_data.dart';
import '../../../core/database/athar_database.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_empty_state.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_scholarly_text.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../isnad/data/isnad_repository.dart';
import '../../isnad/presentation/isnad_providers.dart';
import '../../isnad/presentation/isnad_widgets.dart';
import 'fiqh_labels.dart';
import 'fiqh_providers.dart';

Widget _async<T>(AsyncValue<T> v, Widget Function(T) data) => v.when(
  data: data,
  loading: () => const Center(child: CircularProgressIndicator()),
  error: (e, _) => Center(child: Text('$e')),
);

/// تنبيه ثابت: المادة منقولة للدراسة، لا فتوى ولا حكم معتمد.
class FiqhNotice extends StatelessWidget {
  const FiqhNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      key: const Key('fiqh-notice'),
      padding: const EdgeInsets.all(AtharSpacing.md),
      decoration: BoxDecoration(
        color: cs.tertiaryContainer,
        borderRadius: BorderRadius.circular(AtharRadius.md),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: cs.onTertiaryContainer),
          const SizedBox(width: AtharSpacing.sm),
          Expanded(
            child: Text(
              AppLocalizations.of(context).fiqhNotice,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: cs.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// عنوان طبقة التحرير فوق نصها، فلا تختلط الطبقات.
class FiqhLayer extends StatelessWidget {
  const FiqhLayer(this.label, this.child, {super.key, this.editorial = false});

  final String label;
  final Widget child;
  final bool editorial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AtharSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AtharSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              if (editorial)
                IsnadBadge(AppLocalizations.of(context).isnadProvEditorial),
            ],
          ),
          const SizedBox(height: AtharSpacing.xs),
          child,
        ],
      ),
    );
  }
}

// ------------------------------------------------------------- الرئيسية
class FiqhHomeScreen extends ConsumerStatefulWidget {
  const FiqhHomeScreen({super.key});

  @override
  ConsumerState<FiqhHomeScreen> createState() => _FiqhHomeState();
}

class _FiqhHomeState extends ConsumerState<FiqhHomeScreen> {
  bool _inPositions = false;
  String _q = '';
  String? _chapter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final chapters = ref.watch(fiqhChaptersProvider);
    return AtharPage(
      title: l10n.fiqhTitle,
      actions: [
        PopupMenuButton<String>(
          key: const Key('fiqh-add-menu'),
          icon: const Icon(Icons.add_rounded),
          onSelected: (r) => context.push(r),
          itemBuilder: (_) => [
            PopupMenuItem(
              key: const Key('fiqh-new-issue'),
              value: AppRoutes.fiqhNewIssue,
              child: Text(l10n.fiqhNewIssue),
            ),
            PopupMenuItem(
              value: AppRoutes.isnadNewSource,
              child: Text(l10n.isnadAddSource),
            ),
            PopupMenuItem(
              value: AppRoutes.isnadImport,
              child: Text(l10n.isnadImportTitle),
            ),
          ],
        ),
      ],
      body: AtharListView(
        key: const Key('fiqh-list'),
        children: [
          const FiqhNotice(),
          const SizedBox(height: AtharSpacing.md),
          TextField(
            key: const Key('fiqh-search'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: _inPositions
                  ? l10n.fiqhSearchPositions
                  : l10n.fiqhSearchIssues,
            ),
            onChanged: (v) => setState(() => _q = v),
          ),
          const SizedBox(height: AtharSpacing.sm),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.fiqhSearchIssues)),
              ButtonSegment(
                value: true,
                label: Text(
                  l10n.fiqhSearchPositions,
                  key: const Key('fiqh-mode-positions'),
                ),
              ),
            ],
            selected: {_inPositions},
            onSelectionChanged: (s) => setState(() => _inPositions = s.single),
          ),
          const SizedBox(height: AtharSpacing.md),
          if (!_inPositions)
            _async(chapters, (c) {
              if (c.isEmpty) return const SizedBox.shrink();
              return Wrap(
                spacing: AtharSpacing.sm,
                runSpacing: AtharSpacing.sm,
                children: [
                  ChoiceChip(
                    label: Text(l10n.fiqhAllChapters),
                    selected: _chapter == null,
                    onSelected: (_) => setState(() => _chapter = null),
                  ),
                  for (final e in c.entries)
                    ChoiceChip(
                      key: Key('fiqh-chapter-${e.key}'),
                      label: Text(
                        '${fiqhChapterLabel(l10n, e.key)} (${e.value})',
                      ),
                      selected: _chapter == e.key,
                      onSelected: (_) => setState(() => _chapter = e.key),
                    ),
                ],
              );
            }),
          const SizedBox(height: AtharSpacing.md),
          if (_inPositions) _positions(l10n) else _issues(l10n, chapters),
          const SizedBox(height: AtharSpacing.lg),
          OutlinedButton.icon(
            key: const Key('fiqh-libraries'),
            icon: const Icon(Icons.local_library_outlined),
            label: Text(l10n.fiqhFiqhLibraries),
            onPressed: () => context.push(AppRoutes.libraryRegistry),
          ),
        ],
      ),
    );
  }

  Widget _issues(AppLocalizations l10n, AsyncValue<Map<String, int>> chapters) {
    final issues = ref.watch(
      fiqhIssuesProvider((chapter: _chapter, query: _q)),
    );
    return _async(issues, (list) {
      if (list.isEmpty && _q.isEmpty && (chapters.value?.isEmpty ?? true)) {
        return AtharEmptyState(
          icon: Icons.balance_rounded,
          title: l10n.fiqhTitle,
          message: l10n.fiqhEmpty,
        );
      }
      if (list.isEmpty) return Center(child: Text(l10n.isnadNoResults));
      return Column(
        children: [
          for (final i in list)
            ListTile(
              key: Key('fiqh-issue-${i.id}'),
              leading: const Icon(Icons.balance_rounded),
              title: Text(i.title),
              subtitle: Text(fiqhChapterLabel(l10n, i.chapter)),
              trailing: IsnadBadge(statusLabel(l10n, i.status)),
              onTap: () => context.push(AppRoutes.fiqhIssue(i.id)),
            ),
        ],
      );
    });
  }

  Widget _positions(AppLocalizations l10n) {
    final hits = ref.watch(fiqhPositionSearchProvider(_q));
    return _async(hits, (list) {
      if (list.isEmpty) {
        return Center(child: Text(_q.isEmpty ? '' : l10n.isnadNoResults));
      }
      return Column(
        children: [
          for (final h in list)
            ListTile(
              key: Key('fiqh-position-hit-${h.position.id}'),
              leading: const Icon(Icons.format_quote_rounded),
              title: Text(h.position.quotedText, maxLines: 3),
              subtitle: Text(
                '${fiqhSpeaker(l10n, h.position.school, h.position.scholar)}'
                ' · ${h.issue.title}',
              ),
              onTap: () => context.push(AppRoutes.fiqhIssue(h.issue.id)),
            ),
        ],
      );
    });
  }
}

// --------------------------------------------------------------- المسألة
class FiqhIssueScreen extends ConsumerWidget {
  const FiqhIssueScreen({super.key, required this.issueId});

  final String issueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(fiqhIssueViewProvider(issueId));
    final fav = ref.watch(fiqhFavoriteProvider(issueId)).value ?? false;
    final view = v.value;
    final mine = view != null && view.issue.ownerId == _owner(ref);
    final editable =
        mine &&
        (view.issue.status == ScholarlyStatus.draft ||
            view.issue.status == ScholarlyStatus.rejected);
    return AtharPage(
      title: view?.issue.title ?? l10n.fiqhTitle,
      actions: [
        if (view != null) ...[
          IconButton(
            key: const Key('fiqh-favorite'),
            tooltip: l10n.fiqhFavorite,
            icon: Icon(fav ? Icons.star_rounded : Icons.star_outline_rounded),
            onPressed: () async {
              final favs = await ref.read(favoritesRepositoryProvider.future);
              await favs.toggle(fiqhIssueRef(issueId));
              ref.read(isnadRefreshProvider.notifier).bump();
            },
          ),
          if (view.positions.length > 1)
            IconButton(
              key: const Key('fiqh-compare'),
              tooltip: l10n.fiqhCompare,
              icon: const Icon(Icons.view_column_outlined),
              onPressed: () => context.push(AppRoutes.fiqhCompare(issueId)),
            ),
          if (editable)
            IconButton(
              key: const Key('fiqh-edit-issue'),
              tooltip: l10n.fiqhEditIssue,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppRoutes.fiqhEditIssue(issueId)),
            ),
          if (editable)
            IconButton(
              key: const Key('fiqh-submit'),
              tooltip: l10n.fiqhSubmitIssue,
              icon: const Icon(Icons.send_outlined),
              onPressed: () => _submit(ref, view),
            ),
        ],
      ],
      body: _async(v, (view) {
        if (view == null) return Center(child: Text(l10n.isnadNotFound));
        return _IssueBody(view: view);
      }),
    );
  }

  static String? _owner(WidgetRef ref) =>
      ref.watch(fiqhRepositoryProvider).value?.ownerId;

  /// يرسل المسألة ومسودات المستخدم فيها للمراجعة الشرعية (لا اعتماد هنا).
  Future<void> _submit(WidgetRef ref, FiqhIssueView v) async {
    final repo = await ref.read(fiqhRepositoryProvider.future);
    bool draft(String owner, String status) =>
        owner == repo.ownerId &&
        (status == ScholarlyStatus.draft || status == ScholarlyStatus.rejected);
    await repo.submitForReview(SyncEntity.fiqhIssues, v.issue.id);
    for (final p in v.positions) {
      if (draft(p.ownerId, p.status)) {
        await repo.submitForReview(SyncEntity.fiqhPositions, p.id);
      }
    }
    for (final e in v.evidences) {
      if (draft(e.ownerId, e.status)) {
        await repo.submitForReview(SyncEntity.fiqhEvidences, e.id);
      }
    }
    for (final n in v.editorial) {
      if (draft(n.ownerId, n.status)) {
        await repo.submitForReview(SyncEntity.fiqhEditorialNotes, n.id);
      }
    }
    // المصادر التي تستشهد بها المسألة ترافقها إلى المراجعة: لو بقيت مسودة لما
    // رآها غير صاحبها، فيظهر المعتمد بإحالات لا تنحل عند القارئ.
    for (final s in v.sources.values) {
      if (draft(s.ownerId, s.status)) {
        await repo.submitForReview(SyncEntity.scholarlySources, s.id);
      }
    }
    ref.read(isnadRefreshProvider.notifier).bump();
  }
}

class _IssueBody extends ConsumerWidget {
  const _IssueBody({required this.view});

  final FiqhIssueView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final i = view.issue;
    final pending = ref.watch(fiqhPendingTarjihProvider(i.id)).value ?? 0;
    final general = view.evidencesOf(null);
    return AtharListView(
      key: const Key('fiqh-issue-list'),
      children: [
        AtharCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(i.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: AtharSpacing.xs),
              Wrap(
                spacing: AtharSpacing.sm,
                runSpacing: AtharSpacing.xs,
                children: [
                  IsnadBadge(fiqhChapterLabel(l10n, i.chapter)),
                  ?i.topic == null ? null : IsnadBadge(i.topic!),
                  ?i.classification == null
                      ? null
                      : IsnadBadge(i.classification!),
                  IsnadBadge(statusLabel(l10n, i.status)),
                ],
              ),
              if (i.description != null) ...[
                const SizedBox(height: AtharSpacing.sm),
                Text(i.description!),
              ],
            ],
          ),
        ),
        const SizedBox(height: AtharSpacing.md),
        const FiqhNotice(),
        IsnadSubheader(l10n.fiqhPositions),
        if (view.positions.isEmpty) Text(l10n.fiqhNoPositions),
        for (final p in view.positions) ...[
          FiqhPositionCard(view: view, position: p),
          const SizedBox(height: AtharSpacing.sm),
        ],
        OutlinedButton.icon(
          key: const Key('fiqh-add-position'),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.fiqhAddPosition),
          onPressed: () => context.push(AppRoutes.fiqhAddPosition(i.id)),
        ),
        IsnadSubheader(l10n.fiqhGeneralEvidence),
        for (final e in general) FiqhEvidenceTile(view: view, evidence: e),
        OutlinedButton.icon(
          key: const Key('fiqh-add-evidence'),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.fiqhAddEvidence),
          onPressed: () => context.push(AppRoutes.fiqhAddEvidence(i.id)),
        ),
        IsnadSubheader(l10n.fiqhLayerAnalysis),
        Text(l10n.fiqhEditorialLabel, style: theme.textTheme.bodySmall),
        for (final n in view.editorial)
          AtharCard(
            key: Key('fiqh-note-${n.id}'),
            child: FiqhLayer(
              n.kind == EditorialKind.tarjih
                  ? l10n.fiqhLayerTarjih
                  : l10n.fiqhLayerAnalysis,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(n.body),
                  if (n.sourceId != null)
                    Text(
                      citationText(
                        l10n,
                        view.sources[n.sourceId],
                        volume: n.volume,
                        page: n.page,
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                ],
              ),
              editorial: true,
            ),
          ),
        if (pending > 0)
          Padding(
            padding: const EdgeInsets.only(top: AtharSpacing.sm),
            child: Text(
              '${l10n.fiqhPendingTarjih(pending)} — ${l10n.fiqhTarjihHidden}',
              key: const Key('fiqh-pending-tarjih'),
              style: theme.textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: AtharSpacing.sm),
        OutlinedButton.icon(
          key: const Key('fiqh-add-note'),
          icon: const Icon(Icons.edit_note_rounded),
          label: Text(l10n.fiqhAddNote),
          onPressed: () => context.push(AppRoutes.fiqhAddNote(i.id)),
        ),
        const SizedBox(height: AtharSpacing.lg),
        OutlinedButton.icon(
          key: const Key('fiqh-search-library'),
          icon: const Icon(Icons.travel_explore_rounded),
          label: Text(l10n.fiqhOpenSource),
          onPressed: () => context.push(AppRoutes.librarySearch(i.title)),
        ),
      ],
    );
  }
}

/// قول واحد بقائله ونصه المنقول ومصدره وموضعه، وأدلته تحته. لا دمج.
class FiqhPositionCard extends StatelessWidget {
  const FiqhPositionCard({
    super.key,
    required this.view,
    required this.position,
    this.compact = false,
  });

  final FiqhIssueView view;
  final FiqhPosition position;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = position;
    return AtharCard(
      key: Key('fiqh-position-${p.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AtharSpacing.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                fiqhSpeaker(l10n, p.school, p.scholar),
                style: theme.textTheme.titleMedium,
              ),
              IsnadBadge(statusLabel(l10n, p.status)),
            ],
          ),
          if (p.internalNote != null)
            Text(
              '${l10n.fiqhInternalNote}: ${p.internalNote}',
              style: theme.textTheme.bodySmall,
            ),
          const SizedBox(height: AtharSpacing.xs),
          Text(p.position, style: theme.textTheme.bodyLarge),
          FiqhLayer(l10n.fiqhLayerQuoted, AtharScholarlyText(p.quotedText)),
          const SizedBox(height: AtharSpacing.xs),
          Text(
            citationText(
              l10n,
              view.sources[p.sourceId],
              volume: p.volume,
              page: p.page,
            ),
            key: Key('fiqh-citation-${p.id}'),
            style: theme.textTheme.bodySmall,
          ),
          for (final e in view.evidencesOf(p.id))
            FiqhEvidenceTile(view: view, evidence: e),
          if (!compact)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: Key('fiqh-add-evidence-${p.id}'),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.fiqhAddEvidence),
                onPressed: () => context.push(
                  AppRoutes.fiqhAddEvidence(p.issueId, positionId: p.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// دليل بنوعه ونصه المنقول ووجه استدلاله ومصدره وتخريجه، مع الانتقال إلى
/// الآية أو الحديث وأسانيده.
class FiqhEvidenceTile extends StatelessWidget {
  const FiqhEvidenceTile({
    super.key,
    required this.view,
    required this.evidence,
  });

  final FiqhIssueView view;
  final FiqhEvidence evidence;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final e = evidence;
    final hadith = e.hadithId == null ? null : view.hadiths[e.hadithId];
    final ayah = e.ayahKey?.split(':').map(int.parse).toList();
    return Container(
      key: Key('fiqh-evidence-${e.id}'),
      margin: const EdgeInsets.only(top: AtharSpacing.sm),
      padding: const EdgeInsetsDirectional.only(start: AtharSpacing.md),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: theme.colorScheme.outlineVariant, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FiqhLayer(
            '${l10n.fiqhLayerEvidence} · ${evidenceKindLabel(l10n, e.kind)}'
            '${e.ayahKey == null ? '' : ' ${e.ayahKey}'}',
            AtharScholarlyText(e.evidenceText),
          ),
          if (hadith != null)
            Text(hadith.title, style: theme.textTheme.bodySmall),
          Text(
            citationText(
              l10n,
              view.sources[e.sourceId],
              volume: e.volume,
              page: e.page,
            ),
            style: theme.textTheme.bodySmall,
          ),
          if (e.takhrijSourceId != null)
            Text(
              '${l10n.fiqhTakhrij}: ${citationText(l10n, view.sources[e.takhrijSourceId], volume: e.takhrijVolume, page: e.takhrijPage)}',
              style: theme.textTheme.bodySmall,
            ),
          if (e.istidlal != null)
            FiqhLayer(l10n.fiqhLayerIstidlal, AtharScholarlyText(e.istidlal!)),
          if (e.notes != null)
            FiqhLayer(l10n.fiqhNotes, Text(e.notes!), editorial: true),
          Wrap(
            spacing: AtharSpacing.sm,
            children: [
              if (ayah != null)
                TextButton.icon(
                  key: Key('fiqh-open-ayah-${e.id}'),
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(l10n.fiqhOpenAyah),
                  onPressed: () => context.push(
                    AppRoutes.quranSurah(ayah[0], ayah: ayah[1]),
                  ),
                ),
              if (e.hadithId != null)
                TextButton.icon(
                  key: Key('fiqh-open-hadith-${e.id}'),
                  icon: const Icon(Icons.account_tree_outlined),
                  label: Text(l10n.fiqhOpenHadith),
                  onPressed: () =>
                      context.push(AppRoutes.isnadHadith(e.hadithId!)),
                ),
              if (view.sources[e.sourceId] case final s?)
                TextButton.icon(
                  key: Key('fiqh-open-source-${e.id}'),
                  icon: const Icon(Icons.travel_explore_rounded),
                  label: Text(l10n.fiqhOpenSource),
                  onPressed: () =>
                      context.push(AppRoutes.librarySearch(s.title)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------------- المقارنة
/// الأقوال متجاورة، كل قول في عموده بنصه ومصدره وأدلته. لا دمج ولا ترتيب
/// بالكثرة ولا ترجيح.
class FiqhCompareScreen extends ConsumerWidget {
  const FiqhCompareScreen({super.key, required this.issueId});

  final String issueId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final v = ref.watch(fiqhIssueViewProvider(issueId));
    return AtharPage(
      title: l10n.fiqhCompare,
      body: _async(v, (view) {
        if (view == null) return Center(child: Text(l10n.isnadNotFound));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AtharSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    view.issue.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(l10n.fiqhCompareNote),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                key: const Key('fiqh-compare-columns'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AtharSpacing.md,
                ),
                children: [
                  for (final p in view.positions)
                    SizedBox(
                      width: 300,
                      child: SingleChildScrollView(
                        padding: const EdgeInsetsDirectional.only(
                          end: AtharSpacing.sm,
                          bottom: AtharSpacing.lg,
                        ),
                        child: FiqhPositionCard(
                          view: view,
                          position: p,
                          compact: true,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }
}
