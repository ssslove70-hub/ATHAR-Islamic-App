import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/library_registry.dart';
import '../domain/library_source.dart';
import 'library_labels.dart';
import 'library_search_screen.dart' show openLibraryLink;

/// سجل المكتبات بحسب العلم: حالة تكامل كل مصدر كما وُثقت، والكتب والأنواع
/// مع المكتبات التي تحفظها. لا محتوى منسوخ ولا أحكام آلية.
class LibraryRegistryScreen extends StatelessWidget {
  const LibraryRegistryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AtharPage(
      title: l10n.libRegistry,
      body: ListView(
        key: const Key('library-list'),
        padding: const EdgeInsets.all(AtharSpacing.lg),
        children: [
          Text(
            l10n.libRegistryIntro,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          for (final c in LibraryCategory.values)
            ExpansionTile(
              key: Key('library-category-${c.name}'),
              tilePadding: EdgeInsets.zero,
              title: Text(categoryLabel(l10n, c)),
              subtitle: Text(l10n.libEntries(librariesIn(c).length)),
              children: [
                for (final s in librariesIn(c)) LibraryEntryCard(source: s),
              ],
            ),
        ],
      ),
    );
  }
}

class LibraryEntryCard extends ConsumerWidget {
  const LibraryEntryCard({super.key, required this.source});

  final LibrarySource source;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final base = source.baseUri;
    return Padding(
      padding: const EdgeInsets.only(bottom: AtharSpacing.sm),
      child: AtharCard(
        child: Column(
          key: Key('library-entry-${source.id}'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(source.name(lang), style: theme.textTheme.titleSmall),
            Text(
              integrationLabel(l10n, source.status),
              style: theme.textTheme.labelMedium,
            ),
            if (lang == 'en' && source.note.isNotEmpty)
              Text(source.note, style: theme.textTheme.bodySmall),
            if (source.lastVerifiedAt != null)
              Text(
                '${l10n.libLastVerified}: ${source.lastVerifiedAt}',
                style: theme.textTheme.bodySmall,
              ),
            if (source.heldBy.isNotEmpty) ...[
              Text(l10n.libHeldBy, style: theme.textTheme.labelMedium),
              Wrap(
                spacing: AtharSpacing.xs,
                children: [
                  for (final id in source.heldBy)
                    if (librarySource(id) case final lib?)
                      ActionChip(
                        label: Text(lib.name(lang)),
                        onPressed: lib.baseUri == null
                            ? null
                            : () => openLibraryLink(context, ref, lib.baseUri!),
                      ),
                ],
              ),
            ],
            if (base != null)
              TextButton.icon(
                icon: const Icon(Icons.open_in_new),
                label: Text(base.host),
                onPressed: () => openLibraryLink(context, ref, base),
              ),
          ],
        ),
      ),
    );
  }
}
