import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../core/widgets/athar_status.dart';
import '../../../l10n/generated/app_localizations.dart';
import 'prayer_widgets.dart';

/// مواقيت الصلاة: هيكل الواجهة فقط. لا أوقات قبل المرحلة 9.
class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AtharPage(
      title: l10n.prayerTitle,
      body: AtharListView(
        children: [
          AtharStatusBanner(phase: '9', message: l10n.prayerNotActive),
          AtharSectionHeader(title: l10n.prayerTodayTitle),
          AtharCard(
            padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
            child: Column(
              children: [
                for (final (icon, name) in prayerNames(l10n))
                  ListTile(
                    leading: Icon(icon),
                    title: Text(name, style: theme.textTheme.titleMedium),
                    trailing: Text(
                      '--:--',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
          AtharSectionHeader(title: l10n.settingsTitle),
          AtharCard(
            padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
            child: Column(
              children: [
                for (final (icon, label) in [
                  (Icons.calculate_outlined, l10n.prayerCalcMethod),
                  (Icons.wb_sunny_outlined, l10n.prayerAsrMethod),
                  (Icons.place_outlined, l10n.prayerLocation),
                ])
                  ListTile(
                    enabled: false,
                    leading: Icon(icon),
                    title: Text(label),
                    subtitle: Text(l10n.notSetYet),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
