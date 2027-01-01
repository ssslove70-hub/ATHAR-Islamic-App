import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/review_gateway.dart';
import 'review_providers.dart';

/// قائمة المراجعة: ما في المراجعة من كتابة غير المستخدم، بنصه كما خُزّن.
/// القرار للمعتمد الشرعي، ويحكم فيه الخادم؛ المراجع يطّلع فقط.
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final gateway = ref.watch(reviewGatewayProvider);
    final roles = ref.watch(reviewRolesProvider).value ?? const {};
    final queue = ref.watch(reviewQueueProvider);
    final approver = roles.contains(ReviewRole.approver);

    Widget note(String text, Key key) => Padding(
      key: key,
      padding: const EdgeInsets.all(AtharSpacing.lg),
      child: Text(text, textAlign: TextAlign.center),
    );

    Widget body;
    if (gateway.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (gateway.value == null) {
      body = note(l10n.reviewNoCloud, const Key('review-no-cloud'));
    } else if (roles.isEmpty) {
      body = note(l10n.reviewNoRole, const Key('review-no-role'));
    } else {
      final queueView = queue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            note(l10n.reviewLoadFailed, const Key('review-failed')),
        data: (items) => ListView(
          key: const Key('review-list'),
          padding: const EdgeInsets.all(AtharSpacing.lg),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AtharSpacing.md),
                child: Text(
                  approver
                      ? l10n.reviewServerNotice
                      : l10n.reviewReviewerNotice,
                  key: const Key('review-notice'),
                ),
              ),
            ),
            if (items.isEmpty)
              note(l10n.reviewEmpty, const Key('review-empty'))
            else
              for (final item in items)
                _ReviewCard(item: item, canDecide: approver),
          ],
        ),
      );
      body = TabBarView(children: [queueView, const _ReviewLogView()]);
    }
    final tabs = gateway.value != null && roles.isNotEmpty;

    final scaffold = Scaffold(
      appBar: AppBar(
        title: Text(l10n.reviewTitle),
        bottom: tabs
            ? TabBar(
                tabs: [
                  Tab(
                    key: const Key('review-tab-queue'),
                    text: l10n.reviewTabQueue,
                  ),
                  Tab(
                    key: const Key('review-tab-log'),
                    text: l10n.reviewTabLog,
                  ),
                ],
              )
            : null,
        actions: [
          IconButton(
            key: const Key('review-refresh'),
            tooltip: l10n.reviewRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref
              ..invalidate(reviewQueueProvider)
              ..invalidate(reviewLogProvider),
          ),
        ],
      ),
      body: body,
    );
    return tabs ? DefaultTabController(length: 2, child: scaffold) : scaffold;
  }
}

/// سجل القرارات والتعديلات، للاطلاع فقط، بقيمه كما خزّنها الخادم.
class _ReviewLogView extends ConsumerWidget {
  const _ReviewLogView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final log = ref.watch(reviewLogProvider);
    final data = log.value;
    if (data == null) {
      return log.hasError
          ? Center(
              key: const Key('review-log-failed'),
              child: Text(l10n.reviewLoadFailed, textAlign: TextAlign.center),
            )
          : const Center(child: CircularProgressIndicator());
    }
    if (data.items.isEmpty) {
      return Center(
        key: const Key('review-log-empty'),
        child: Text(l10n.reviewLogEmpty),
      );
    }
    return ListView.builder(
      key: const Key('review-log-list'),
      itemCount: data.items.length + (data.hasMore ? 1 : 0),
      itemBuilder: (context, i) {
        if (i == data.items.length) {
          return Padding(
            padding: const EdgeInsets.all(AtharSpacing.md),
            child: Column(
              children: [
                if (data.pageFailed)
                  Text(
                    l10n.reviewLoadFailed,
                    key: const Key('review-log-page-failed'),
                    textAlign: TextAlign.center,
                  ),
                OutlinedButton(
                  key: const Key('review-log-more'),
                  onPressed: ref.read(reviewLogProvider.notifier).loadMore,
                  child: Text(l10n.reviewLogMore),
                ),
              ],
            ),
          );
        }
        final r = data.items[i];
        return ListTile(
          key: Key('review-log-${r.id}'),
          title: Text(
            '${l10n.reviewAction(r.action)} · ${l10n.reviewEntity(r.entity)}',
          ),
          subtitle: SelectableText(
            [
              r.createdAt,
              'row_id: ${r.rowId}',
              'owner_id: ${r.actor}',
              if (r.sourceId != null) 'source_id: ${r.sourceId}',
              if (r.note != null && r.note!.isNotEmpty) 'note: ${r.note}',
            ].join('\n'),
          ),
        );
      },
    );
  }
}

class _ReviewCard extends ConsumerStatefulWidget {
  const _ReviewCard({required this.item, required this.canDecide});

  final ReviewItem item;
  final bool canDecide;

  @override
  ConsumerState<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends ConsumerState<_ReviewCard> {
  bool _busy = false;

  Future<void> _decide(bool approve) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(
          approve ? l10n.reviewConfirmApprove : l10n.reviewConfirmReject,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.reviewCancel),
          ),
          FilledButton(
            key: const Key('review-confirm'),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(approve ? l10n.reviewApprove : l10n.reviewReject),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final actions = await ref.read(reviewActionsProvider.future);
    if (actions == null || !mounted) return;
    setState(() => _busy = true);
    final refused = await actions.decide(widget.item, approve: approve);
    if (!mounted) return;
    setState(() => _busy = false);
    final messenger = ScaffoldMessenger.of(context);
    if (refused == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reviewDone)));
      ref.invalidate(reviewQueueProvider);
    } else {
      messenger.showSnackBar(
        SnackBar(
          key: const Key('review-refused'),
          content: Text(
            refused == 'offline'
                ? l10n.reviewOffline
                : l10n.reviewRefused(refused),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final item = widget.item;
    return Card(
      key: Key('review-item-${item.id}'),
      child: Padding(
        padding: const EdgeInsets.all(AtharSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.reviewEntity(item.entity),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AtharSpacing.sm),
            // الحقول كما خزّنها كاتبها، بأسماء أعمدتها، دون تلخيص. منطقة تحديد
            // واحدة للبطاقة، لا عنصر ضغط مطوّل صغير لكل حقل.
            SelectionArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final f in item.shown)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AtharSpacing.xs),
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${f.key}: ',
                              style: theme.textTheme.labelMedium,
                            ),
                            TextSpan(text: '${f.value}'),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (widget.canDecide) ...[
              const SizedBox(height: AtharSpacing.sm),
              Wrap(
                spacing: AtharSpacing.sm,
                runSpacing: AtharSpacing.sm,
                alignment: WrapAlignment.end,
                children: [
                  OutlinedButton(
                    key: Key('review-reject-${item.id}'),
                    onPressed: _busy ? null : () => _decide(false),
                    child: Text(l10n.reviewReject),
                  ),
                  FilledButton(
                    key: Key('review-approve-${item.id}'),
                    onPressed: _busy ? null : () => _decide(true),
                    child: Text(l10n.reviewApprove),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
