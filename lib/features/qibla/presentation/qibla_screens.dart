import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_feature_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../core/widgets/athar_status.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../core/widgets/athar_empty_state.dart';
import '../../clock/presentation/clock_format.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/qibla_calculator.dart';
import 'compass_dial.dart';
import 'qibla_providers.dart';

List<String> _directions(AppLocalizations l10n) => [
  l10n.dirNorth,
  l10n.dirEast,
  l10n.dirSouth,
  l10n.dirWest,
];

/// معاينة القرص مع تنبيه صريح بأنه غير مرتبط بالمستشعر.
class _DialPreview extends StatelessWidget {
  const _DialPreview();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AtharCard(
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, c) => Directionality(
              textDirection: TextDirection.ltr,
              child: CompassDial(
                key: const Key('compass-dial'),
                labels: _directions(l10n),
                size: c.maxWidth.clamp(160, 280),
              ),
            ),
          ),
          const SizedBox(height: AtharSpacing.md),
          AtharStatusChip(
            icon: Icons.visibility_outlined,
            label: l10n.compassPreview,
          ),
          const SizedBox(height: AtharSpacing.sm),
          Text(
            l10n.northNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

String compassPointName(AppLocalizations l10n, CompassPoint p) => switch (p) {
  CompassPoint.north => l10n.compassPointNorth,
  CompassPoint.northEast => l10n.compassPointNorthEast,
  CompassPoint.east => l10n.compassPointEast,
  CompassPoint.southEast => l10n.compassPointSouthEast,
  CompassPoint.south => l10n.compassPointSouth,
  CompassPoint.southWest => l10n.compassPointSouthWest,
  CompassPoint.west => l10n.compassPointWest,
  CompassPoint.northWest => l10n.compassPointNorthWest,
};

/// المسافة تُقرَّب لأقرب 10 كم فوق 100 كم، فالحساب الكروي لا يبرر دقة أكبر.
int roundedQiblaKm(double km) =>
    km >= 100 ? (km / 10).round() * 10 : km.round();

/// شاشة القبلة: اتجاه محسوب من موقع الصلاة اليدوي، على قرص ثابت.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final view = ref.watch(qiblaViewProvider);
    final fmt = ClockFormat(context, ref.watch(settingsProvider));
    void openSettings() => context.push(AppRoutes.prayerSettings);

    final ready = view is QiblaReady ? view : null;
    final withLocation = view is QiblaWithLocation ? view : null;
    final angle = ready == null ? null : fmt.decimal(ready.geometry.bearing, 1);
    final direction = ready == null
        ? null
        : compassPointName(l10n, ready.geometry.compassPoint);
    final distance = withLocation == null
        ? null
        : l10n.qiblaDistanceValue(
            fmt.grouped(roundedQiblaKm(withLocation.geometry.distanceKm)),
          );

    final stateCard = switch (view) {
      QiblaNoLocation() => AtharEmptyState(
        key: const Key('qibla-no-location'),
        icon: Icons.place_outlined,
        title: l10n.qiblaNoLocationTitle,
        message: l10n.qiblaNoLocationBody,
        action: FilledButton.icon(
          key: const Key('qibla-set-location'),
          onPressed: openSettings,
          icon: const Icon(Icons.edit_location_alt_outlined),
          label: Text(l10n.qiblaSetLocation),
        ),
      ),
      QiblaAtKaaba() => AtharEmptyState(
        key: const Key('qibla-at-kaaba'),
        icon: Icons.mosque_outlined,
        title: l10n.qiblaAtKaabaTitle,
        message: l10n.qiblaAtKaabaBody,
      ),
      QiblaNearAntipode() => AtharEmptyState(
        key: const Key('qibla-antipode'),
        icon: Icons.public_outlined,
        title: l10n.qiblaAntipodeTitle,
        message: l10n.qiblaAntipodeBody,
      ),
      QiblaReady() => null,
    };

    return AtharPage(
      title: l10n.qiblaTitle,
      body: AtharListView(
        children: [
          AtharCard(
            key: const Key('qibla-computed-note'),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.calculate_outlined,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AtharSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.qiblaComputedTitle,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: AtharSpacing.xs),
                      Text(l10n.qiblaComputedBody, style: muted),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AtharSpacing.md),
          if (stateCard != null) ...[
            AtharCard(
              child: SizedBox(width: double.infinity, child: stateCard),
            ),
            const SizedBox(height: AtharSpacing.md),
          ],
          AtharCard(
            // يمتد العمود بعرض البطاقة كغيرها، والقرص في وسطه.
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LayoutBuilder(
                  builder: (context, c) => Center(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: CompassDial(
                        key: const Key('compass-dial'),
                        labels: _directions(l10n),
                        size: c.maxWidth.clamp(160, 280),
                        qiblaBearing: ready?.geometry.bearing,
                        semanticLabel: ready == null
                            ? l10n.qiblaDialNoLine
                            : l10n.qiblaDialSemantics(angle!, direction!),
                      ),
                    ),
                  ),
                ),
                if (ready != null) ...[
                  const SizedBox(height: AtharSpacing.sm),
                  Text(
                    l10n.qiblaArrowLegend,
                    textAlign: TextAlign.center,
                    style: muted,
                  ),
                ],
              ],
            ),
          ),
          if (ready?.isDirectionSensitive ?? false) ...[
            const SizedBox(height: AtharSpacing.md),
            AtharCard(
              key: const Key('qibla-sensitive'),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: theme.colorScheme.error,
                  ),
                  const SizedBox(width: AtharSpacing.md),
                  Expanded(child: Text(l10n.qiblaSensitiveNote)),
                ],
              ),
            ),
          ],
          const SizedBox(height: AtharSpacing.md),
          AtharCard(
            padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
            child: Column(
              children: [
                _ValueTile(
                  key: const Key('qibla-angle'),
                  icon: Icons.architecture_rounded,
                  label: l10n.qiblaAngle,
                  value: angle == null ? '—' : l10n.qiblaAngleValue(angle),
                ),
                _ValueTile(
                  key: const Key('qibla-direction'),
                  icon: Icons.explore_outlined,
                  label: l10n.qiblaDirection,
                  value: direction ?? '—',
                ),
                _ValueTile(
                  key: const Key('qibla-distance'),
                  icon: Icons.straighten_rounded,
                  label: l10n.qiblaDistance,
                  value: distance ?? '—',
                ),
                _ValueTile(
                  icon: Icons.edit_location_outlined,
                  label: l10n.qiblaLocationSource,
                  value: withLocation == null ? '—' : l10n.qiblaLocationManual,
                ),
              ],
            ),
          ),
          if (withLocation != null) ...[
            const SizedBox(height: AtharSpacing.md),
            AtharCard(
              key: const Key('qibla-location'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.place_outlined),
                    title: Text(
                      withLocation.location.label ??
                          _coordinates(l10n, withLocation),
                    ),
                    subtitle: withLocation.location.label == null
                        ? null
                        : Text(_coordinates(l10n, withLocation)),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: OutlinedButton.icon(
                      key: const Key('qibla-change-location'),
                      onPressed: openSettings,
                      icon: const Icon(Icons.edit_location_alt_outlined),
                      label: Text(l10n.qiblaChangeLocation),
                    ),
                  ),
                ],
              ),
            ),
          ],
          AtharSectionHeader(title: l10n.qiblaLimitsTitle),
          AtharCard(
            key: const Key('qibla-limits'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in [
                  l10n.qiblaLimitTrueNorth,
                  l10n.qiblaLimitSphere,
                  l10n.qiblaLimitCoordinates,
                  l10n.qiblaLimitInterference,
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: AtharSpacing.sm),
                    child: Text('• $line', style: theme.textTheme.bodyMedium),
                  ),
              ],
            ),
          ),
          AtharSectionHeader(title: l10n.calibrationTitle),
          AtharFeatureCard(
            icon: Icons.screen_rotation_alt_rounded,
            title: l10n.calibrationTitle,
            description: l10n.calibrationBody,
          ),
          const SizedBox(height: AtharSpacing.md),
          AtharFeatureCard(
            key: const Key('open-compass'),
            icon: Icons.explore_outlined,
            title: l10n.compassTitle,
            onTap: () => context.push(AppRoutes.compass),
          ),
        ],
      ),
    );
  }

  String _coordinates(AppLocalizations l10n, QiblaWithLocation v) =>
      l10n.prayerCoordinates(
        v.location.latitude.toStringAsFixed(4),
        v.location.longitude.toStringAsFixed(4),
      );
}

class _ValueTile extends StatelessWidget {
  const _ValueTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(label, style: theme.textTheme.labelLarge),
        subtitle: Text(value, style: theme.textTheme.titleMedium),
      ),
    );
  }
}

class CompassScreen extends StatelessWidget {
  const CompassScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AtharPage(
      title: l10n.compassTitle,
      body: AtharListView(
        children: [
          AtharStatusBanner(phase: '9', message: l10n.compassNotActive),
          const SizedBox(height: AtharSpacing.lg),
          const _DialPreview(),
          AtharSectionHeader(title: l10n.calibrationTitle),
          AtharFeatureCard(
            icon: Icons.screen_rotation_alt_rounded,
            title: l10n.calibrationTitle,
            description: l10n.calibrationBody,
          ),
        ],
      ),
    );
  }
}
