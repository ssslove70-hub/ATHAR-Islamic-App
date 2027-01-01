import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_page_header.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/external_link_launcher.dart';
import '../domain/research_source.dart';
import '../domain/research_sources.dart';
import 'research_query_controller.dart';
import 'research_source_view.dart';
import 'widgets/research_source_card.dart';

/// واجهة البحث العلمي الموحّد — المرحلة الأولى: بحث خارجي فقط.
///
/// يكتب المستخدم عبارته وينسخها ثم يفتح الموقع الرسمي للمصدر. لا يجلب أثر أي
/// نتيجة ولا يحفظ العبارة ولا يرسلها، ولا يرتّب المصادر في ترتيب موحّد.
class ResearchSearchScreen extends ConsumerStatefulWidget {
  const ResearchSearchScreen({super.key});

  @override
  ConsumerState<ResearchSearchScreen> createState() => _ResearchSearchScreenState();
}

class _ResearchSearchScreenState extends ConsumerState<ResearchSearchScreen> {
  late final TextEditingController _text;

  @override
  void initState() {
    super.initState();
    _text = TextEditingController(text: ref.read(researchQueryProvider));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _copyQuery() async {
    final query = ref.read(researchQueryProvider).trim();
    if (query.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: query));
    if (!mounted) return;
    _showMessage(AppLocalizations.of(context).researchCopied);
  }

  Future<void> _open(ResearchSource source) async {
    final l10n = AppLocalizations.of(context);
    final ok = await ref.read(externalLinkLauncherProvider).open(source.uri);
    if (ok || !mounted) return;
    _showMessage(
      l10n.researchOpenFailed,
      action: SnackBarAction(
        label: l10n.researchCopyLink,
        onPressed: () async {
          await Clipboard.setData(ClipboardData(text: source.url));
          if (mounted) _showMessage(l10n.researchLinkCopied);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final query = ref.watch(researchQueryProvider);
    final hasQuery = query.trim().isNotEmpty;

    return AtharPage(
      title: l10n.researchTitle,
      body: AtharListView(
        children: [
          AtharPageHeader(
            icon: Icons.travel_explore_rounded,
            title: l10n.researchTitle,
            subtitle: l10n.researchSubtitle,
          ),
          const SizedBox(height: AtharSpacing.lg),
          AtharCard(
            key: const Key('research-note'),
            elevated: false,
            color: theme.colorScheme.secondaryContainer,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, color: theme.colorScheme.onSecondaryContainer),
                const SizedBox(width: AtharSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.researchNoteTitle,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AtharSpacing.xxs),
                      Text(
                        l10n.researchNote,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSecondaryContainer),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          TextField(
            key: const Key('research-query'),
            controller: _text,
            onChanged: ref.read(researchQueryProvider.notifier).set,
            textInputAction: TextInputAction.done,
            maxLength: 300,
            decoration: InputDecoration(
              labelText: l10n.researchQueryLabel,
              hintText: l10n.researchQueryHint,
              prefixIcon: const Icon(Icons.search_rounded),
              counterText: '',
              border: const OutlineInputBorder(),
              suffixIcon: hasQuery
                  ? IconButton(
                      key: const Key('research-clear'),
                      tooltip: l10n.researchClear,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _text.clear();
                        ref.read(researchQueryProvider.notifier).clear();
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: AtharSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              key: const Key('research-copy'),
              onPressed: hasQuery ? _copyQuery : null,
              icon: const Icon(Icons.copy_rounded, size: AtharSizes.iconSm + 2),
              label: Text(l10n.researchCopy),
              style: FilledButton.styleFrom(minimumSize: const Size(AtharSizes.minTouch, AtharSizes.minTouch)),
            ),
          ),
          for (final group in ResearchSourceGroup.values) ...[
            AtharSectionHeader(key: Key('research-group-${group.name}'), title: researchGroupTitle(l10n, group)),
            LayoutBuilder(
              builder: (context, c) {
                final columns = c.maxWidth >= 560 ? 2 : 1;
                final width = (c.maxWidth - AtharSpacing.md * (columns - 1)) / columns;
                return Wrap(
                  spacing: AtharSpacing.md,
                  runSpacing: AtharSpacing.md,
                  children: [
                    for (final source in researchSourcesIn(group))
                      SizedBox(
                        width: width,
                        child: ResearchSourceCard(
                          key: Key('research-source-${source.id}'),
                          source: source,
                          onOpen: () => _open(source),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
          const SizedBox(height: AtharSpacing.lg),
          // المكتبة المركزية: بحث موحد وسجل المكتبات (في آخر الصفحة).
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.tonalIcon(
              key: const Key('research-open-library'),
              onPressed: () => context.push(
                hasQuery ? AppRoutes.librarySearch(query.trim()) : AppRoutes.library,
              ),
              icon: const Icon(Icons.local_library_outlined, size: AtharSizes.iconSm + 2),
              label: Text(l10n.libTitle),
              style: FilledButton.styleFrom(minimumSize: const Size(AtharSizes.minTouch, AtharSizes.minTouch)),
            ),
          ),
          const SizedBox(height: AtharSpacing.xl),
        ],
      ),
    );
  }
}
