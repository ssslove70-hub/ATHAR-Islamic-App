import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_empty_state.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clock/presentation/clock_format.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/calculation_method.dart';
import '../domain/prayer_location.dart';
import '../domain/prayer_settings.dart';
import '../domain/prayer_times.dart';
import 'prayer_labels.dart';
import 'prayer_providers.dart';
import 'prayer_widgets.dart';

/// مواقيت الصلاة. لا أوقات قبل اختيار طريقة الحساب والموقع.
class PrayerScreen extends ConsumerWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(prayerViewProvider).value;
    void openSettings() => context.push(AppRoutes.prayerSettings);
    final settingsButton = FilledButton.icon(
      key: const Key('prayer-open-settings'),
      onPressed: openSettings,
      icon: const Icon(Icons.tune_rounded),
      label: Text(l10n.prayerOpenSettings),
    );
    return AtharPage(
      title: l10n.prayerTitle,
      actions: [
        IconButton(
          tooltip: l10n.prayerSettingsTitle,
          onPressed: openSettings,
          icon: const Icon(Icons.tune_rounded),
        ),
      ],
      body: AtharListView(
        children: switch (view) {
          PrayerReady() => [
              AtharCard(
                child: SizedBox(
                  width: double.infinity,
                  child: PrayerNextSummary(view: view, large: true),
                ),
              ),
              AtharSectionHeader(title: l10n.prayerTodayTitle),
              _TodayList(view: view),
              AtharSectionHeader(title: l10n.prayerSettingsTitle),
              _Details(
                settings: view.settings,
                method: view.method,
                location: view.location,
              ),
              const SizedBox(height: AtharSpacing.lg),
              Center(child: settingsButton),
            ],
          PrayerUnavailable() => [
              AtharCard(
                child: AtharEmptyState(
                  icon: Icons.event_busy_outlined,
                  title: l10n.prayerUnavailableTitle,
                  message: l10n.prayerUnavailableBody,
                  action: settingsButton,
                ),
              ),
              AtharSectionHeader(title: l10n.prayerSettingsTitle),
              _Details(
                settings: view.settings,
                method: view.method,
                location: view.location,
              ),
            ],
          PrayerNotConfigured() || null => [
              AtharCard(
                child: AtharEmptyState(
                  icon: Icons.mosque_outlined,
                  title: l10n.prayerSetupTitle,
                  message: l10n.prayerSetupBody,
                  action: settingsButton,
                ),
              ),
              if (view case PrayerNotConfigured(:final missing)) ...[
                const SizedBox(height: AtharSpacing.lg),
                AtharCard(
                  padding:
                      const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
                  child: Column(
                    children: [
                      for (final m in missing)
                        ListTile(
                          leading:
                              const Icon(Icons.radio_button_unchecked_rounded),
                          title: Text(
                            m == PrayerSetupMissing.method
                                ? l10n.prayerMissingMethod
                                : l10n.prayerMissingLocation,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
        },
      ),
    );
  }
}

class _TodayList extends ConsumerWidget {
  const _TodayList({required this.view});

  final PrayerReady view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final format = ClockFormat(context, ref.watch(settingsProvider));
    return AtharCard(
      padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
      child: Column(
        children: [
          for (final p in Prayer.values)
            Builder(
              builder: (context) {
                final current = p == view.currentToday;
                final time = formatPrayerTime(
                  format,
                  view.today.timeOf(p),
                  view.location.timeZoneId,
                );
                final name = l10n.prayerName(p);
                final comma =
                    Localizations.localeOf(context).languageCode == 'ar'
                        ? '، '
                        : ', ';
                return Semantics(
                  key: Key('prayer-row-${p.name}'),
                  container: true,
                  selected: current,
                  label: current
                      ? '${l10n.prayerRowSemantics(name, time)}$comma${l10n.prayerCurrent}'
                      : l10n.prayerRowSemantics(name, time),
                  excludeSemantics: true,
                  child: ListTile(
                    selected: current,
                    selectedTileColor:
                        scheme.primaryContainer.withValues(alpha: 0.45),
                    leading: Icon(prayerIcon(p)),
                    title: Text(name, style: theme.textTheme.titleMedium),
                    subtitle: current ? Text(l10n.prayerCurrent) : null,
                    trailing: Text(time, style: theme.textTheme.titleMedium),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// الطريقة ووسم توثيقها، والمذهب، والقاعدة، والموقع، وتنبيه عدم الحفظ.
class _Details extends StatelessWidget {
  const _Details({
    required this.settings,
    required this.method,
    required this.location,
  });

  final PrayerSettings settings;
  final CalculationMethod method;
  final PrayerLocation location;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final coordinates = l10n.prayerCoordinates(
      location.latitude.toStringAsFixed(4),
      location.longitude.toStringAsFixed(4),
    );
    final showRule =
        location.latitude.abs() > 48 || settings.highLatitudeRule != null;
    return AtharCard(
      padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: const Icon(Icons.calculate_outlined),
            title: Text(l10n.methodName(method)),
            subtitle: Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(
                      referenceLevelIcon(method.referenceLevel),
                      size: 16,
                    ),
                  ),
                  TextSpan(text: ' ${l10n.referenceLevelText(method.referenceLevel)}'),
                  if (method.id == CalculationMethod.ummAlQura.id)
                    TextSpan(text: '\n${l10n.prayerUmmAlQuraRamadanNote}'),
                ],
              ),
              key: const Key('prayer-method-reference'),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.wb_sunny_outlined),
            title: Text(l10n.prayerAsrMethod),
            subtitle: Text(l10n.asrName(settings.madhab)),
          ),
          if (showRule)
            ListTile(
              leading: const Icon(Icons.public_rounded),
              title: Text(
                l10n.prayerRuleValue(
                  l10n.highLatitudeName(settings.highLatitudeRule),
                ),
              ),
            ),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(location.label ?? coordinates),
            subtitle: Text(
              [
                if (location.label != null) coordinates,
                l10n.prayerTimeZoneValue(location.timeZoneId),
              ].join('\n'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AtharSpacing.lg,
              AtharSpacing.xs,
              AtharSpacing.lg,
              AtharSpacing.sm,
            ),
            child: Text(
              l10n.prayerNotSavedNote,
              key: const Key('prayer-not-saved'),
              style: muted,
            ),
          ),
        ],
      ),
    );
  }
}
