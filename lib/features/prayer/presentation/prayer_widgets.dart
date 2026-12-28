import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_empty_state.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clock/data/time_zone_service.dart';
import '../../clock/presentation/clock_format.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/prayer_times.dart';
import 'prayer_labels.dart';
import 'prayer_providers.dart';

/// وقت صلاة (لحظة UTC) بالتوقيت المحلي لمنطقة الموقع، بدقة الدقيقة.
String formatPrayerTime(ClockFormat format, DateTime utc, String zoneId) {
  final local = TimeZoneService.inZone(utc, zoneId);
  final period = format.period(local);
  final time = format.timeMinutes(local);
  return period == null ? time : '$time $period';
}

/// القادمة ووقتها والمتبقي. يُقرأ لقارئ الشاشة جملة واحدة.
class PrayerNextSummary extends ConsumerWidget {
  const PrayerNextSummary({super.key, required this.view, this.large = false});

  final PrayerReady view;
  final bool large;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final format = ClockFormat(context, ref.watch(settingsProvider));
    final next = view.next;
    if (next == null) {
      return Text(l10n.prayerNoNext, style: theme.textTheme.titleMedium);
    }
    final isTomorrow = next.time != view.today.timeOf(next.prayer);
    final name = isTomorrow
        ? '${l10n.prayerName(next.prayer)} (${l10n.prayerTomorrow})'
        : l10n.prayerName(next.prayer);
    final time = formatPrayerTime(format, next.time, view.location.timeZoneId);
    final remaining = l10n.prayerRemaining(format.duration(view.remaining!));
    final label = TextStyle(color: scheme.onSurfaceVariant);
    return Semantics(
      container: true,
      label: l10n.prayerNextSemantics(name, time, remaining),
      excludeSemantics: true,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.end,
        spacing: AtharSpacing.lg,
        runSpacing: AtharSpacing.sm,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.prayerNext,
                style: theme.textTheme.labelMedium?.merge(label),
              ),
              Text(
                name,
                style: large
                    ? theme.textTheme.headlineMedium
                    : theme.textTheme.headlineSmall,
              ),
              Text(time, style: theme.textTheme.titleMedium),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.prayerCountdown,
                style: theme.textTheme.labelMedium?.merge(label),
              ),
              Text(
                remaining,
                key: const Key('prayer-remaining'),
                style: theme.textTheme.titleLarge
                    ?.copyWith(color: scheme.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// بطاقة مواقيت الصلاة في الرئيسية. لا أوقات قبل الإعداد.
class PrayerOverviewCard extends ConsumerWidget {
  const PrayerOverviewCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(prayerViewProvider).value;
    final Widget child = switch (view) {
      PrayerReady() => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrayerNextSummary(view: view),
            const SizedBox(height: AtharSpacing.lg),
            PrayerTimeline(current: view.currentToday),
          ],
        ),
      PrayerUnavailable() => AtharEmptyState(
          compact: true,
          icon: Icons.event_busy_outlined,
          title: l10n.prayerUnavailableTitle,
          message: l10n.prayerUnavailableBody,
        ),
      PrayerNotConfigured() || null => AtharEmptyState(
          compact: true,
          icon: Icons.mosque_outlined,
          title: l10n.prayerSetupTitle,
          message: l10n.prayerNotActive,
        ),
    };
    return AtharCard(
      key: const Key('prayer-card'),
      onTap: onTap,
      child: SizedBox(width: double.infinity, child: child),
    );
  }
}

/// تسلسل الصلوات الست، مع إبراز الحالية إن وُجدت. زخرفي لقارئ الشاشة،
/// فالمعلومة نفسها في ملخص القادمة وقائمة الأوقات.
class PrayerTimeline extends StatelessWidget {
  const PrayerTimeline({super.key, this.current});

  final Prayer? current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const prayers = Prayer.values;
    Widget line(bool visible) => Expanded(
          child: Container(
            height: 2,
            color: visible ? scheme.outlineVariant : Colors.transparent,
          ),
        );
    return ExcludeSemantics(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < prayers.length; i++)
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      line(i != 0),
                      Container(
                        key: prayers[i] == current
                            ? const Key('prayer-timeline-current')
                            : null,
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: prayers[i] == current
                              ? scheme.primary
                              : scheme.surface,
                          border: Border.all(
                            color: prayers[i] == current
                                ? scheme.primary
                                : scheme.outline,
                            width: 2,
                          ),
                        ),
                      ),
                      line(i != prayers.length - 1),
                    ],
                  ),
                  const SizedBox(height: AtharSpacing.xs),
                  Text(
                    l10n.prayerName(prayers[i]),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: prayers[i] == current
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
