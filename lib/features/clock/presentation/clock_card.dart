import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/hijri_date.dart';
import 'clock_providers.dart';

/// بطاقة الساعة الحية مع التاريخين الهجري والميلادي.
class ClockCard extends ConsumerWidget {
  const ClockCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final snapshot = ref.watch(clockSnapshotProvider);
    return Card(
      key: const Key('clock-card'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: snapshot.when(
          data: (s) => _ClockContent(snapshot: s),
          loading: () => const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text(l10n.hijriOutOfRange),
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
    final locale = Localizations.localeOf(context).toLanguageTag();
    final lang = Localizations.localeOf(context).languageCode;

    final seconds = settings.showSeconds ? ':ss' : '';
    final timePattern =
        settings.use24HourClock ? 'HH:mm$seconds' : 'hh:mm$seconds a';
    final time = DateFormat(timePattern, locale).format(snapshot.localTime);
    final weekday = DateFormat.EEEE(locale).format(snapshot.localTime);
    final gregorian =
        DateFormat('d MMMM y', locale).format(snapshot.localTime);
    final numbers = NumberFormat.decimalPattern(locale);
    final hijri = snapshot.hijri;
    final hijriText = hijri == null
        ? l10n.hijriOutOfRange
        : '${numbers.format(hijri.day)} ${hijriMonthName(hijri.month, lang)} '
            '${numbers.format(hijri.year)} ${l10n.hijriSuffix}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          time,
          key: const Key('clock-time'),
          textAlign: TextAlign.center,
          style: theme.textTheme.displaySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${l10n.timeZone}: ${snapshot.timeZoneId}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.outline),
        ),
        const Divider(height: 28),
        Text(
          weekday,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        _DateRow(
          key: const Key('hijri-date'),
          label: l10n.hijriDate,
          value: hijriText,
          emphasized: true,
        ),
        const SizedBox(height: 8),
        _DateRow(
          key: const Key('gregorian-date'),
          label: l10n.gregorianDate,
          value: '$gregorian ${l10n.gregorianSuffix}',
        ),
        const SizedBox(height: 16),
        Text(
          settings.hijriAdjustmentDays == 0
              ? l10n.calendarUsed
              : '${l10n.calendarUsed} — ${l10n.hijriAdjustment(_signed(settings.hijriAdjustmentDays))}',
          style: theme.textTheme.labelMedium
              ?.copyWith(color: theme.colorScheme.tertiary),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.hijriDisclaimer,
          key: const Key('hijri-disclaimer'),
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.outline),
        ),
      ],
    );
  }

  static String _signed(int v) => v > 0 ? '+$v' : '$v';
}

class _DateRow extends StatelessWidget {
  const _DateRow({
    super.key,
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.outline),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: (emphasized
                    ? theme.textTheme.titleLarge
                    : theme.textTheme.titleMedium)
                ?.copyWith(
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
