import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../clock/data/time_zone_service.dart';
import '../../clock/domain/hijri_converter.dart';
import 'settings_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final zones = {...curatedTimeZoneIds, settings.timeZoneId}.toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _Header(l10n.language),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<String>(
              key: const Key('language-selector'),
              segments: [
                ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
                ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
              ],
              selected: {settings.languageCode},
              onSelectionChanged: (s) => controller.setLanguage(s.first),
            ),
          ),
          _Header(l10n.appearance),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => controller.setThemeMode(s.first),
            ),
          ),
          ListTile(
            title: Text(l10n.fontScale),
            subtitle: Slider(
              value: settings.fontScale,
              min: 1.0,
              max: 2.0,
              divisions: 4,
              label: '${(settings.fontScale * 100).round()}%',
              onChanged: controller.setFontScale,
            ),
          ),
          _Header(l10n.clockAndCalendar),
          SwitchListTile(
            key: const Key('use-24h'),
            title: Text(l10n.use24Hour),
            value: settings.use24HourClock,
            onChanged: controller.setUse24HourClock,
          ),
          ListTile(
            title: Text(l10n.timeZone),
            trailing: DropdownButton<String>(
              key: const Key('time-zone-selector'),
              value: settings.timeZoneId,
              items: [
                for (final z in zones)
                  DropdownMenuItem(value: z, child: Text(z)),
              ],
              onChanged: (z) {
                if (z != null) controller.setTimeZone(z);
              },
            ),
          ),
          SwitchListTile(
            key: const Key('show-seconds'),
            title: Text(l10n.showSeconds),
            value: settings.showSeconds,
            onChanged: controller.setShowSeconds,
          ),
          ListTile(
            title: Text(
              l10n.hijriAdjustment(
                settings.hijriAdjustmentDays > 0
                    ? '+${settings.hijriAdjustmentDays}'
                    : '${settings.hijriAdjustmentDays}',
              ),
            ),
            subtitle: Text(l10n.calendarUsed),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<int>(
              key: const Key('hijri-adjustment'),
              showSelectedIcon: false,
              segments: [
                for (var d = -maxHijriAdjustmentDays;
                    d <= maxHijriAdjustmentDays;
                    d++)
                  ButtonSegment(value: d, label: Text(d > 0 ? '+$d' : '$d')),
              ],
              selected: {settings.hijriAdjustmentDays},
              onSelectionChanged: (s) => controller.setHijriAdjustment(s.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              l10n.hijriDisclaimer,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.settingsNotPersisted,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.tertiary),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .titleSmall
              ?.copyWith(color: Theme.of(context).colorScheme.primary),
        ),
      );
}
