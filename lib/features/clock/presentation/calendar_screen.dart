import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_buttons.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/hijri_converter.dart';
import '../domain/hijri_date.dart';
import '../domain/month_calendar.dart';
import 'analog_clock.dart';
import 'clock_format.dart';
import 'clock_providers.dart';

/// الساعة والتقويم: ساعة رقمية/تناظرية، وعرض الشهرين الهجري والميلادي.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

enum _MonthMode { hijri, gregorian }

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  _MonthMode _mode = _MonthMode.hijri;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final snapshot = ref.watch(clockSnapshotProvider);
    final f = ClockFormat(context, settings);

    return AtharPage(
      title: l10n.calendarTitle,
      body: snapshot.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(l10n.hijriOutOfRange)),
        data: (s) => AtharListView(
          children: [
            Center(
              child: SegmentedButton<ClockFace>(
                key: const Key('clock-face-selector'),
                segments: [
                  ButtonSegment(value: ClockFace.digital, icon: const Icon(Icons.schedule_rounded), label: Text(l10n.clockFaceDigital)),
                  ButtonSegment(value: ClockFace.analog, icon: const Icon(Icons.watch_later_outlined), label: Text(l10n.clockFaceAnalog)),
                ],
                selected: {settings.clockFace},
                onSelectionChanged: (v) => controller.setClockFace(v.first),
              ),
            ),
            const SizedBox(height: AtharSpacing.lg),
            AtharCard(
              child: Column(
                children: [
                  if (settings.clockFace == ClockFace.analog)
                    LayoutBuilder(
                      builder: (context, c) => AnalogClock(
                        key: const Key('analog-clock'),
                        time: s.localTime,
                        showSeconds: settings.showSeconds,
                        size: c.maxWidth.clamp(120, 240),
                      ),
                    )
                  else
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        [f.time(s.localTime), ?f.period(s.localTime)].join(' '),
                        key: const Key('calendar-digital'),
                        textDirection: TextDirection.ltr,
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w300,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  const SizedBox(height: AtharSpacing.md),
                  Text(f.weekday(s.localTime), style: theme.textTheme.titleMedium),
                  if (s.hijri != null)
                    Text(
                      f.hijri(s.hijri!),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                  Text(
                    f.gregorian(s.localTime),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: AtharSpacing.xs),
                  Text(
                    '${l10n.timeZone}: ${s.timeZoneId}',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            AtharSectionHeader(
              title: _mode == _MonthMode.hijri ? l10n.hijriMonthView : l10n.gregorianMonthView,
              subtitle: _mode == _MonthMode.hijri ? l10n.calendarUsed : null,
            ),
            Center(
              child: SegmentedButton<_MonthMode>(
                key: const Key('month-mode'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: _MonthMode.hijri, label: Text(l10n.hijriDate)),
                  ButtonSegment(value: _MonthMode.gregorian, label: Text(l10n.gregorianDate)),
                ],
                selected: {_mode},
                onSelectionChanged: (v) => setState(() => _mode = v.first),
              ),
            ),
            const SizedBox(height: AtharSpacing.md),
            AtharCard(
              child: _mode == _MonthMode.hijri
                  ? _HijriMonth(
                      today: s.localTime,
                      converter: ref.watch(hijriConverterProvider),
                      adjustment: settings.hijriAdjustmentDays,
                      format: f,
                    )
                  : _GregorianMonth(today: s.localTime, format: f),
            ),
            const SizedBox(height: AtharSpacing.md),
            Text(
              l10n.hijriDisclaimer,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AtharSpacing.lg),
            Center(
              child: AtharPrimaryButton(
                icon: Icons.tune_rounded,
                label: l10n.dateSettings,
                onPressed: () => context.push(AppRoutes.settings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HijriMonth extends StatelessWidget {
  const _HijriMonth({
    required this.today,
    required this.converter,
    required this.adjustment,
    required this.format,
  });

  final DateTime today;
  final HijriConverter converter;
  final int adjustment;
  final ClockFormat format;

  @override
  Widget build(BuildContext context) {
    final List<CalendarDay> days;
    try {
      days = MonthCalendar(converter).hijriMonthOf(today, adjustmentDays: adjustment);
    } on HijriOutOfRangeException {
      return Text(AppLocalizations.of(context).hijriOutOfRange);
    }
    final first = days.first;
    final todayCivil = DateTime(today.year, today.month, today.day);
    return _MonthGrid(
      key: const Key('hijri-month-grid'),
      title: '${hijriMonthName(first.hijri.month, format.lang)} ${format.hijriYear(first.hijri)}',
      firstDay: first.gregorian,
      cells: [
        for (final d in days)
          _Cell(
            primary: format.number(d.hijri.day),
            secondary: format.number(d.gregorian.day),
            isToday: d.gregorian == todayCivil,
          ),
      ],
    );
  }
}

class _GregorianMonth extends StatelessWidget {
  const _GregorianMonth({required this.today, required this.format});

  final DateTime today;
  final ClockFormat format;

  @override
  Widget build(BuildContext context) {
    final days = MonthCalendar.gregorianMonthOf(today);
    return _MonthGrid(
      key: const Key('gregorian-month-grid'),
      title: DateFormat('MMMM y', format.locale).format(today),
      firstDay: days.first,
      cells: [
        for (final d in days)
          _Cell(primary: format.number(d.day), isToday: d.day == today.day),
      ],
    );
  }
}

class _Cell {
  const _Cell({required this.primary, this.secondary, this.isToday = false});
  final String primary;
  final String? secondary;
  final bool isToday;
}

class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    super.key,
    required this.title,
    required this.firstDay,
    required this.cells,
  });

  final String title;
  final DateTime firstDay;
  final List<_Cell> cells;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ml = MaterialLocalizations.of(context);
    final firstIndex = ml.firstDayOfWeekIndex;
    final blanks = MonthCalendar.leadingBlanks(firstDay, firstIndex);
    final headers = [for (var i = 0; i < 7; i++) ml.narrowWeekdays[(firstIndex + i) % 7]];
    final all = <_Cell?>[...List.filled(blanks, null), ...cells];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
        const SizedBox(height: AtharSpacing.md),
        Row(
          children: [
            for (final h in headers)
              Expanded(
                child: Text(
                  h,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
          ],
        ),
        const SizedBox(height: AtharSpacing.sm),
        for (var row = 0; row * 7 < all.length; row++)
          Row(
            children: [
              for (var col = 0; col < 7; col++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final idx = row * 7 + col;
                      final cell = idx < all.length ? all[idx] : null;
                      if (cell == null) return const SizedBox(height: 48);
                      return Container(
                        margin: const EdgeInsets.all(2),
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: cell.isToday ? scheme.primary : null,
                          borderRadius: BorderRadius.circular(AtharRadius.sm),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                cell.primary,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  color: cell.isToday ? scheme.onPrimary : null,
                                  fontWeight: cell.isToday ? FontWeight.w700 : null,
                                ),
                              ),
                              if (cell.secondary != null)
                                Text(
                                  cell.secondary!,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: cell.isToday
                                        ? scheme.onPrimary.withValues(alpha: 0.8)
                                        : scheme.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
