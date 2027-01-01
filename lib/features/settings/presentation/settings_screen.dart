import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clock/data/time_zone_service.dart';
import '../../clock/domain/hijri_converter.dart';
import '../domain/app_settings.dart';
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
    final chevron = Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;

    Widget section(String title, List<Widget> children) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AtharSectionHeader(title: title),
            AtharCard(
              padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
          ],
        );
    Widget padded(Widget child) => Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AtharSpacing.lg,
            vertical: AtharSpacing.sm,
          ),
          child: child,
        );

    return AtharPage(
      title: l10n.settingsTitle,
      body: AtharListView(
        children: [
          section(l10n.language, [
            padded(
              SegmentedButton<String>(
                key: const Key('language-selector'),
                segments: [
                  ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
                  ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
                ],
                selected: {settings.languageCode},
                onSelectionChanged: (s) => controller.setLanguage(s.first),
              ),
            ),
          ]),
          section(l10n.appearance, [
            padded(
              SegmentedButton<ThemeMode>(
                key: const Key('theme-selector'),
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: ThemeMode.system, icon: const Icon(Icons.brightness_auto_outlined), label: Text(l10n.themeSystem)),
                  ButtonSegment(value: ThemeMode.light, icon: const Icon(Icons.light_mode_outlined), label: Text(l10n.themeLight)),
                  ButtonSegment(value: ThemeMode.dark, icon: const Icon(Icons.dark_mode_outlined), label: Text(l10n.themeDark)),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (s) => controller.setThemeMode(s.first),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.format_size_rounded),
              title: Text(l10n.fontScale),
              trailing: Text('${(settings.fontScale * 100).round()}%'),
            ),
            Slider(
              key: const Key('font-scale'),
              value: settings.fontScale,
              min: AppSettings.minFontScale,
              max: AppSettings.maxFontScale,
              divisions: 4,
              label: '${(settings.fontScale * 100).round()}%',
              onChanged: controller.setFontScale,
            ),
          ]),
          section(l10n.settingsSectionClock, [
            SwitchListTile(
              key: const Key('use-24h'),
              secondary: const Icon(Icons.schedule_rounded),
              title: Text(l10n.use24Hour),
              value: settings.use24HourClock,
              onChanged: controller.setUse24HourClock,
            ),
            SwitchListTile(
              key: const Key('show-seconds'),
              secondary: const Icon(Icons.timer_outlined),
              title: Text(l10n.showSeconds),
              value: settings.showSeconds,
              onChanged: controller.setShowSeconds,
            ),
            ListTile(
              leading: const Icon(Icons.watch_later_outlined),
              title: Text(l10n.clockFace),
            ),
            padded(
              SegmentedButton<ClockFace>(
                key: const Key('settings-clock-face'),
                segments: [
                  ButtonSegment(value: ClockFace.digital, label: Text(l10n.clockFaceDigital)),
                  ButtonSegment(value: ClockFace.analog, label: Text(l10n.clockFaceAnalog)),
                ],
                selected: {settings.clockFace},
                onSelectionChanged: (s) => controller.setClockFace(s.first),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.public_rounded),
              title: Text(l10n.timeZone),
            ),
            padded(
              DropdownButton<String>(
                key: const Key('time-zone-selector'),
                isExpanded: true,
                value: settings.timeZoneId,
                items: [
                  for (final z in zones)
                    DropdownMenuItem(value: z, child: Text(z, textDirection: TextDirection.ltr)),
                ],
                onChanged: (z) {
                  if (z != null) controller.setTimeZone(z);
                },
              ),
            ),
          ]),
          section(l10n.settingsSectionHijri, [
            ListTile(
              leading: const Icon(Icons.nights_stay_outlined),
              title: Text(
                l10n.hijriAdjustment(
                  settings.hijriAdjustmentDays > 0
                      ? '+${settings.hijriAdjustmentDays}'
                      : '${settings.hijriAdjustmentDays}',
                ),
              ),
              subtitle: Text(l10n.calendarUsed),
            ),
            padded(
              SegmentedButton<int>(
                key: const Key('hijri-adjustment'),
                showSelectedIcon: false,
                segments: [
                  for (var d = -maxHijriAdjustmentDays; d <= maxHijriAdjustmentDays; d++)
                    ButtonSegment(value: d, label: Text(d > 0 ? '+$d' : '$d')),
                ],
                selected: {settings.hijriAdjustmentDays},
                onSelectionChanged: (s) => controller.setHijriAdjustment(s.first),
              ),
            ),
            padded(
              Text(
                l10n.hijriDisclaimer,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ]),
          section(l10n.settingsSectionNotifications, [
            ListTile(
              enabled: false,
              leading: const Icon(Icons.notifications_none_rounded),
              title: Text(l10n.notifications),
              subtitle: Text(l10n.notificationsSoon),
            ),
          ]),
          section(l10n.accountTitle, [
            ListTile(
              key: const Key('open-account'),
              leading: const Icon(Icons.cloud_sync_outlined),
              title: Text(l10n.accountTitle),
              subtitle: Text(l10n.accountSubtitle),
              trailing: Icon(chevron),
              onTap: () => context.push(AppRoutes.account),
            ),
          ]),
          section(l10n.settingsSectionPrivacy, [
            ListTile(
              key: const Key('open-privacy'),
              leading: const Icon(Icons.shield_outlined),
              title: Text(l10n.privacyTitle),
              subtitle: Text(l10n.privacySubtitle),
              trailing: Icon(chevron),
              onTap: () => context.push(AppRoutes.privacy),
            ),
          ]),
          section(l10n.settingsSectionAbout, [
            ListTile(
              key: const Key('open-about'),
              leading: const Icon(Icons.info_outline_rounded),
              title: Text(l10n.aboutTitle),
              subtitle: Text(l10n.appTagline),
              trailing: Icon(chevron),
              onTap: () => context.push(AppRoutes.about),
            ),
          ]),
          const SizedBox(height: AtharSpacing.lg),
          Text(
            l10n.settingsNotPersisted,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onTertiaryContainer),
          ),
        ],
      ),
    );
  }
}
