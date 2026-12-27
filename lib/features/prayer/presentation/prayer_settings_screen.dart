import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clock/data/time_zone_service.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/calculation_method.dart';
import '../domain/high_latitude_rule.dart';
import '../domain/madhab.dart';
import '../domain/prayer_settings.dart';
import '../domain/prayer_times.dart';
import 'prayer_labels.dart';

/// عرض المحتوى الذي يبدأ عنده التخطيط بعمودين.
const _twoColumnWidth = 760.0;

/// إعدادات المواقيت: الطريقة، والعصر، وخطوط العرض العالية، والتعديلات،
/// والموقع اليدوي. كلها في الذاكرة حتى يُضاف الحفظ.
class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final prayer = ref.watch(settingsProvider.select((s) => s.prayer));
    final controller = ref.read(settingsProvider.notifier);
    final theme = Theme.of(context);

    final note = Padding(
      padding: const EdgeInsets.only(top: AtharSpacing.sm),
      child: Text(
        l10n.prayerNotSavedNote,
        key: const Key('prayer-settings-not-saved'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
    final method = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtharSectionHeader(title: l10n.prayerCalcMethod),
        _MethodPicker(prayer: prayer),
      ],
    );
    final showRule =
        (prayer.location?.latitude.abs() ?? 0) > 48 ||
        prayer.highLatitudeRule != null;
    final others = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AtharSectionHeader(title: l10n.prayerLocation),
        const _LocationForm(),
        AtharSectionHeader(title: l10n.prayerAsrMethod),
        AtharCard(
          child: SegmentedButton<AsrMadhab>(
            key: const Key('prayer-asr'),
            segments: [
              for (final m in AsrMadhab.values)
                ButtonSegment(value: m, label: Text(l10n.asrName(m))),
            ],
            selected: {prayer.madhab},
            onSelectionChanged: (s) => controller.setAsrMadhab(s.first),
          ),
        ),
        if (showRule) ...[
          AtharSectionHeader(
            title: l10n.prayerHighLatitude,
            subtitle: l10n.prayerHighLatitudeHint,
          ),
          AtharCard(
            padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
            child: RadioGroup<HighLatitudeRule?>(
              groupValue: prayer.highLatitudeRule,
              onChanged: controller.setHighLatitudeRule,
              child: Column(
                key: const Key('prayer-high-latitude'),
                children: [
                  for (final rule in <HighLatitudeRule?>[
                    null,
                    ...HighLatitudeRule.values,
                  ])
                    RadioListTile<HighLatitudeRule?>(
                      value: rule,
                      title: Text(l10n.highLatitudeName(rule)),
                    ),
                ],
              ),
            ),
          ),
        ],
        AtharSectionHeader(
          title: l10n.prayerAdjustments,
          subtitle: l10n.prayerAdjustmentsHint,
        ),
        _Adjustments(prayer: prayer),
        const SizedBox(height: AtharSpacing.lg),
        Center(
          child: OutlinedButton.icon(
            key: const Key('prayer-reset'),
            onPressed: controller.resetPrayerSettings,
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l10n.prayerReset),
          ),
        ),
      ],
    );

    return AtharPage(
      title: l10n.prayerSettingsTitle,
      body: AtharListView(
        children: [
          note,
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < _twoColumnWidth) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [method, others],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: method),
                  const SizedBox(width: AtharSpacing.lg),
                  Expanded(child: others),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MethodPicker extends ConsumerWidget {
  const _MethodPicker({required this.prayer});

  final PrayerSettings prayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(settingsProvider.notifier);
    return AtharCard(
      padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
      child: RadioGroup<String>(
        groupValue: prayer.methodId,
        onChanged: (id) {
          if (id != null) controller.setPrayerMethod(id);
        },
        child: Column(
          children: [
            for (final m in CalculationMethod.values)
              RadioListTile<String>(
                key: Key('prayer-method-${m.id}'),
                value: m.id,
                title: Text(l10n.methodName(m)),
                subtitle: Text.rich(
                  TextSpan(
                    children: [
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Icon(
                          referenceLevelIcon(m.referenceLevel),
                          size: 16,
                        ),
                      ),
                      TextSpan(
                        text: ' ${l10n.referenceLevelText(m.referenceLevel)}',
                      ),
                      if (m.id == CalculationMethod.ummAlQura.id)
                        TextSpan(text: '\n${l10n.prayerUmmAlQuraRamadanNote}'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Adjustments extends ConsumerWidget {
  const _Adjustments({required this.prayer});

  final PrayerSettings prayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(settingsProvider.notifier);
    const max = PrayerSettings.maxAdjustmentMinutes;
    return AtharCard(
      padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
      child: Column(
        children: [
          for (final p in Prayer.values)
            Builder(
              builder: (context) {
                final value = prayer.adjustments.of(p);
                final name = l10n.prayerName(p);
                final shown = value > 0 ? '+$value' : '$value';
                return ListTile(
                  key: Key('prayer-adjust-${p.name}'),
                  title: Text(name),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        key: Key('prayer-adjust-${p.name}-minus'),
                        tooltip: l10n.prayerAdjustDecrease(name),
                        onPressed: value <= -max
                            ? null
                            : () =>
                                  controller.setPrayerAdjustment(p, value - 1),
                        icon: const Icon(Icons.remove_rounded),
                      ),
                      Semantics(
                        label: l10n.prayerAdjustValue(name, shown),
                        excludeSemantics: true,
                        child: SizedBox(
                          width: 40,
                          child: Text(
                            shown,
                            key: Key('prayer-adjust-${p.name}-value'),
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                      ),
                      IconButton(
                        key: Key('prayer-adjust-${p.name}-plus'),
                        tooltip: l10n.prayerAdjustIncrease(name),
                        onPressed: value >= max
                            ? null
                            : () =>
                                  controller.setPrayerAdjustment(p, value + 1),
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

/// يحوّل الأرقام العربية-الهندية والفارسية والفاصلة العشرية العربية
/// وعلامات الطرح إلى صيغة يقرؤها double.tryParse.
double? parseCoordinate(String input) {
  final buffer = StringBuffer();
  for (final c in input.trim().runes) {
    if (c >= 0x0660 && c <= 0x0669) {
      buffer.writeCharCode(0x30 + c - 0x0660);
    } else if (c >= 0x06F0 && c <= 0x06F9) {
      buffer.writeCharCode(0x30 + c - 0x06F0);
    } else if (c == 0x066B || c == 0x060C || c == 0x2C) {
      buffer.write('.');
    } else if (c == 0x2212 || c == 0x2013) {
      buffer.write('-');
    } else if (c == 0x200E || c == 0x200F || c == 0x061C) {
      // علامات الاتجاه لا معنى لها في الرقم.
    } else {
      buffer.writeCharCode(c);
    }
  }
  final text = buffer.toString();
  if (!RegExp(r'^[+-]?\d+(\.\d+)?$').hasMatch(text)) return null;
  return double.tryParse(text);
}

class _LocationForm extends ConsumerStatefulWidget {
  const _LocationForm();

  @override
  ConsumerState<_LocationForm> createState() => _LocationFormState();
}

class _LocationFormState extends ConsumerState<_LocationForm> {
  late final TextEditingController _label;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  String _zoneText = '';
  String? _latitudeError;
  String? _longitudeError;
  String? _zoneError;

  /// يتغير عند المسح ليُعاد بناء حقل المنطقة فارغًا.
  int _zoneFieldVersion = 0;
  late final List<String> _zones = TimeZoneService.allIds();

  @override
  void initState() {
    super.initState();
    final location = ref.read(settingsProvider).prayer.location;
    _label = TextEditingController(text: location?.label ?? '');
    _latitude = TextEditingController(
      text: location?.latitude.toString() ?? '',
    );
    _longitude = TextEditingController(
      text: location?.longitude.toString() ?? '',
    );
    _zoneText = location?.timeZoneId ?? '';
  }

  @override
  void dispose() {
    _label.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    final lat = parseCoordinate(_latitude.text);
    final lon = parseCoordinate(_longitude.text);
    final zone = _zoneText.trim();
    setState(() {
      _latitudeError = lat == null || lat.abs() > 90
          ? l10n.locationErrorLatitude
          : null;
      _longitudeError = lon == null || lon.abs() > 180
          ? l10n.locationErrorLongitude
          : null;
      _zoneError = _zones.contains(zone) ? null : l10n.locationErrorTimeZone;
    });
    if (_latitudeError != null ||
        _longitudeError != null ||
        _zoneError != null) {
      return;
    }
    ref
        .read(settingsProvider.notifier)
        .setPrayerLocation(
          latitude: lat!,
          longitude: lon!,
          timeZoneId: zone,
          label: _label.text,
        );
  }

  void _clear() {
    ref.read(settingsProvider.notifier).clearPrayerLocation();
    setState(() {
      _label.clear();
      _latitude.clear();
      _longitude.clear();
      _zoneText = '';
      _zoneFieldVersion++;
      _latitudeError = _longitudeError = _zoneError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const gap = SizedBox(height: AtharSpacing.md);
    const numberKeyboard = TextInputType.numberWithOptions(
      signed: true,
      decimal: true,
    );
    return AtharCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const Key('prayer-location-label'),
            controller: _label,
            decoration: InputDecoration(labelText: l10n.locationLabelField),
          ),
          gap,
          TextField(
            key: const Key('prayer-location-latitude'),
            controller: _latitude,
            keyboardType: numberKeyboard,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: l10n.locationLatitude,
              helperText: l10n.locationLatitudeHint,
              errorText: _latitudeError,
            ),
          ),
          gap,
          TextField(
            key: const Key('prayer-location-longitude'),
            controller: _longitude,
            keyboardType: numberKeyboard,
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(
              labelText: l10n.locationLongitude,
              helperText: l10n.locationLongitudeHint,
              errorText: _longitudeError,
            ),
          ),
          gap,
          Autocomplete<String>(
            key: ValueKey(_zoneFieldVersion),
            initialValue: TextEditingValue(text: _zoneText),
            optionsBuilder: (value) {
              final query = value.text.trim().toLowerCase();
              if (query.isEmpty) return const Iterable<String>.empty();
              return _zones
                  .where((z) => z.toLowerCase().contains(query))
                  .take(20);
            },
            onSelected: (z) => setState(() => _zoneText = z),
            fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
              return TextField(
                key: const Key('prayer-location-zone'),
                controller: controller,
                focusNode: focusNode,
                textDirection: TextDirection.ltr,
                onChanged: (text) => _zoneText = text,
                onSubmitted: (_) => onSubmitted(),
                decoration: InputDecoration(
                  labelText: l10n.locationTimeZone,
                  helperText: l10n.locationTimeZoneHint,
                  errorText: _zoneError,
                ),
              );
            },
          ),
          gap,
          Text(
            l10n.locationAccuracyNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          gap,
          Wrap(
            spacing: AtharSpacing.md,
            runSpacing: AtharSpacing.sm,
            alignment: WrapAlignment.end,
            children: [
              TextButton.icon(
                key: const Key('prayer-location-clear'),
                onPressed: _clear,
                icon: const Icon(Icons.clear_rounded),
                label: Text(l10n.locationClear),
              ),
              FilledButton.icon(
                key: const Key('prayer-location-save'),
                onPressed: _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(l10n.locationSave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
