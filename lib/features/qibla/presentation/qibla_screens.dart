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
import 'compass_dial.dart';

List<String> _directions(AppLocalizations l10n) =>
    [l10n.dirNorth, l10n.dirEast, l10n.dirSouth, l10n.dirWest];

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
          AtharStatusChip(icon: Icons.visibility_outlined, label: l10n.compassPreview),
          const SizedBox(height: AtharSpacing.sm),
          Text(
            l10n.northNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AtharCard(
      padding: const EdgeInsets.all(AtharSpacing.md),
      child: Column(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: AtharSpacing.xs),
          Text(label, textAlign: TextAlign.center, style: theme.textTheme.labelMedium),
          Text('—', style: theme.textTheme.titleLarge),
        ],
      ),
    );
  }
}

class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return AtharPage(
      title: l10n.qiblaTitle,
      body: AtharListView(
        children: [
          AtharStatusBanner(phase: '9', message: l10n.qiblaNotActive),
          const SizedBox(height: AtharSpacing.lg),
          const _DialPreview(),
          const SizedBox(height: AtharSpacing.md),
          Row(
            children: [
              Expanded(child: _Metric(label: l10n.qiblaAngle, icon: Icons.architecture_rounded)),
              const SizedBox(width: AtharSpacing.sm),
              Expanded(child: _Metric(label: l10n.qiblaDistance, icon: Icons.straighten_rounded)),
              const SizedBox(width: AtharSpacing.sm),
              Expanded(child: _Metric(label: l10n.qiblaAccuracy, icon: Icons.gps_fixed_rounded)),
            ],
          ),
          const SizedBox(height: AtharSpacing.md),
          AtharCard(
            child: Row(
              children: [
                Icon(Icons.navigation_outlined, color: theme.colorScheme.outline),
                const SizedBox(width: AtharSpacing.md),
                Expanded(child: Text(l10n.qiblaArrowLegend, style: theme.textTheme.bodySmall)),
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
