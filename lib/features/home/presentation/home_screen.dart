import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_buttons.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_empty_state.dart';
import '../../../core/widgets/athar_logo.dart';
import '../../../core/widgets/athar_motion.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../core/widgets/athar_status.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clock/presentation/clock_card.dart';
import '../../clock/presentation/clock_providers.dart';
import '../../prayer/presentation/prayer_widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    var i = 0;
    return AtharPage(
      body: AtharListView(
        children: [
          AtharFadeIn(index: i++, child: const _HomeHeader()),
          const SizedBox(height: AtharSpacing.lg),
          AtharFadeIn(
            index: i++,
            child: ClockCard(onTap: () => context.push(AppRoutes.calendar)),
          ),
          AtharSectionHeader(title: l10n.prayerCardTitle),
          AtharFadeIn(
            index: i++,
            child: PrayerOverviewCard(onTap: () => context.push(AppRoutes.prayer)),
          ),
          AtharSectionHeader(title: l10n.quickAccessTitle),
          AtharFadeIn(index: i++, child: const _QuickAccessGrid()),
          AtharSectionHeader(title: l10n.journeyTitle, subtitle: l10n.journeySubtitle),
          AtharFadeIn(index: i++, child: const _JourneyCard()),
          AtharSectionHeader(title: l10n.todayTitle),
          AtharFadeIn(
            index: i++,
            child: AtharCard(
              child: AtharEmptyState(
                compact: true,
                icon: Icons.event_note_outlined,
                title: l10n.todayEmptyTitle,
                message: l10n.todayEmptyBody,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends ConsumerWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hour = ref.watch(clockSnapshotProvider).value?.localTime.hour;
    final partOfDay = hour == null
        ? l10n.appTagline
        : (hour >= 4 && hour < 12 ? l10n.goodMorning : l10n.goodEvening);
    return Padding(
      padding: const EdgeInsets.only(top: AtharSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AtharLogo(semanticLabel: l10n.appTitle),
              const SizedBox(width: AtharSpacing.md),
              Expanded(
                // يصغر الاسم ولا ينكسر سطره إذا ضاق المكان (مثل ATHAR بالإنجليزية).
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.appTitle,
                    maxLines: 1,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                ),
              ),
              Tooltip(
                message: l10n.accountSoon,
                child: CircleAvatar(
                  radius: 20,
                  backgroundColor: theme.colorScheme.surfaceContainerHigh,
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                    semanticLabel: l10n.accountSoon,
                  ),
                ),
              ),
              const SizedBox(width: AtharSpacing.xs),
              AtharIconButton(
                icon: Icons.notifications_none_rounded,
                tooltip: l10n.notificationsSoon,
                onPressed: null,
              ),
              const SizedBox(width: AtharSpacing.xs),
              AtharIconButton(
                key: const Key('open-settings'),
                icon: Icons.settings_outlined,
                tooltip: l10n.openSettings,
                onPressed: () => context.push(AppRoutes.settings),
              ),
              // على الهاتف: زر «المزيد» (على اللوحي يوجد في NavigationRail).
              if (MediaQuery.sizeOf(context).width < AtharBreakpoints.medium) ...[
                const SizedBox(width: AtharSpacing.xs),
                AtharIconButton(
                  key: const Key('open-more'),
                  icon: Icons.grid_view_rounded,
                  tooltip: l10n.moreTitle,
                  onPressed: () => context.push(AppRoutes.more),
                ),
              ],
            ],
          ),
          const SizedBox(height: AtharSpacing.lg),
          Text(l10n.greeting, style: theme.textTheme.headlineMedium),
          Text(
            partOfDay,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <(Key, IconData, String, VoidCallback)>[
      (const Key('qa-mushaf'), Icons.menu_book_rounded, l10n.qaMushaf, () => context.go(AppRoutes.quran)),
      (const Key('qa-hifz'), Icons.auto_stories_rounded, l10n.qaHifz, () => context.go(AppRoutes.memorization)),
      (const Key('qa-adhkar'), Icons.wb_twilight_rounded, l10n.qaAdhkar, () => context.push(AppRoutes.adhkar)),
      (const Key('qa-qibla'), Icons.explore_rounded, l10n.qaQibla, () => context.push(AppRoutes.qibla)),
      (const Key('qa-prayer'), Icons.mosque_rounded, l10n.qaPrayer, () => context.push(AppRoutes.prayer)),
      (const Key('qa-sciences'), Icons.school_rounded, l10n.qaSciences, () => context.go(AppRoutes.sciences)),
      (const Key('qa-assistant'), Icons.forum_rounded, l10n.qaAssistant, () => context.go(AppRoutes.assistant)),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 560 ? 4 : 3;
        final width = (c.maxWidth - AtharSpacing.md * (columns - 1)) / columns;
        return Wrap(
          spacing: AtharSpacing.md,
          runSpacing: AtharSpacing.md,
          children: [
            for (final (key, icon, label, onTap) in items)
              SizedBox(
                width: width,
                child: _QuickAccessTile(key: key, icon: icon, label: label, onTap: onTap),
              ),
          ],
        );
      },
    );
  }
}

class _QuickAccessTile extends StatelessWidget {
  const _QuickAccessTile({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AtharCard(
      onTap: onTap,
      semanticLabel: label,
      padding: const EdgeInsets.symmetric(
        vertical: AtharSpacing.lg,
        horizontal: AtharSpacing.sm,
      ),
      child: ExcludeSemantics(
        child: Column(
          children: [
            Container(
              width: AtharSizes.featureIconBox,
              height: AtharSizes.featureIconBox,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
                border: Border.all(color: scheme.tertiary.withValues(alpha: 0.5)),
              ),
              child: Icon(icon, color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: AtharSpacing.sm),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _JourneyCard extends StatelessWidget {
  const _JourneyCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final journeys = <(IconData, String)>[
      (Icons.menu_book_rounded, l10n.journeyQuran),
      (Icons.lightbulb_outline_rounded, l10n.journeyKnowledge),
      (Icons.self_improvement_rounded, l10n.journeyWorship),
    ];
    return AtharCard(
      onTap: () => context.push(AppRoutes.journeys),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (icon, title) in journeys) ...[
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.primary),
                const SizedBox(width: AtharSpacing.md),
                Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
                AtharStatusChip(label: l10n.journeyNotStarted),
              ],
            ),
            const SizedBox(height: AtharSpacing.md),
          ],
          Text(
            l10n.journeyStartNote,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
