import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/settings_controller.dart';
import 'clock_format.dart';
import 'clock_providers.dart';

/// البطاقة البارزة في الرئيسية: الساعة الحية والتاريخان، مع إبراز الهجري.
class ClockCard extends ConsumerWidget {
  const ClockCard({super.key, this.onTap});

  /// فتح شاشة الساعة والتقويم.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snapshot = ref.watch(clockSnapshotProvider);
    final brightness = Theme.of(context).brightness;
    return AtharCard(
      key: const Key('clock-card'),
      gradient: AtharGradients.hero(brightness),
      borderRadius: AtharRadius.hero,
      padding: const EdgeInsets.all(AtharSpacing.xl - 4),
      onTap: onTap,
      semanticLabel: onTap == null ? null : l10n.openCalendar,
      child: snapshot.when(
        data: (s) => _ClockContent(snapshot: s),
        loading: () => const SizedBox(
          height: 160,
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        ),
        error: (e, _) => Text(
          l10n.hijriOutOfRange,
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class _ClockContent extends ConsumerWidget {
  const _ClockContent({required this.snapshot});

  final ClockSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final f = ClockFormat(context, settings);
    final t = snapshot.localTime;
    final hijri = snapshot.hijri;
    const onHero = Colors.white;
    final muted = Colors.white.withValues(alpha: 0.78);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // اليوم + المنطقة الزمنية.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AtharSpacing.sm,
          runSpacing: AtharSpacing.xs,
          children: [
            Text(
              f.weekday(t),
              style: theme.textTheme.titleMedium?.copyWith(color: onHero),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AtharSpacing.sm + 2,
                vertical: AtharSpacing.xxs + 1,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AtharRadius.pill),
              ),
              child: Text(
                '${l10n.timeZone}: ${snapshot.timeZoneId}',
                style: theme.textTheme.labelSmall?.copyWith(color: muted),
              ),
            ),
          ],
        ),
        const SizedBox(height: AtharSpacing.md),
        // الساعة الرقمية.
        Directionality(
          textDirection: TextDirection.ltr,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  f.time(t),
                  key: const Key('clock-time'),
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: onHero,
                    fontWeight: FontWeight.w300,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    letterSpacing: 1,
                  ),
                ),
                if (f.period(t) != null) ...[
                  const SizedBox(width: AtharSpacing.sm),
                  Text(
                    f.period(t)!,
                    style: theme.textTheme.titleMedium?.copyWith(color: muted),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AtharSpacing.lg),
        // التاريخ الهجري البارز.
        Container(
          key: const Key('hijri-date'),
          padding: const EdgeInsets.all(AtharSpacing.md + 2),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(AtharRadius.md),
            border: Border.all(color: AppColors.matteGold.withValues(alpha: 0.7)),
          ),
          child: hijri == null
              ? Text(l10n.hijriOutOfRange, style: const TextStyle(color: onHero))
              : Row(
                  children: [
                    Text(
                      f.hijriDay(hijri),
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: AppColors.goldLight,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(width: AtharSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.hijriDate,
                            style: theme.textTheme.labelSmall?.copyWith(color: muted),
                          ),
                          Text(
                            '${f.hijriDay(hijri)} ${f.hijriMonth(hijri)} ${f.hijriYear(hijri)}',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: onHero,
                              fontFamily: AtharFonts.naskh,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
        const SizedBox(height: AtharSpacing.md),
        // التاريخ الميلادي.
        Row(
          key: const Key('gregorian-date'),
          children: [
            Icon(Icons.event_outlined, size: AtharSizes.iconSm, color: muted),
            const SizedBox(width: AtharSpacing.sm),
            Flexible(
              child: Text(
                l10n.gregorianDate,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ),
            const SizedBox(width: AtharSpacing.sm),
            Expanded(
              flex: 2,
              child: Text(
                f.gregorian(t),
                textAlign: TextAlign.end,
                style: theme.textTheme.titleSmall?.copyWith(color: onHero),
              ),
            ),
          ],
        ),
        const Divider(height: AtharSpacing.xl, color: Colors.white24),
        Text(
          settings.hijriAdjustmentDays == 0
              ? l10n.calendarUsed
              : '${l10n.calendarUsed} — ${f.adjustment()}',
          style: theme.textTheme.labelMedium?.copyWith(color: AppColors.goldLight),
        ),
        const SizedBox(height: AtharSpacing.xs),
        Text(
          l10n.hijriDisclaimer,
          key: const Key('hijri-disclaimer'),
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}
