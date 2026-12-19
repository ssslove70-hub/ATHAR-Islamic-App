import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_info.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/widgets/athar_buttons.dart';
import '../../../core/widgets/athar_card.dart';
import '../../../core/widgets/athar_feature_card.dart';
import '../../../core/widgets/athar_logo.dart';
import '../../../core/widgets/athar_page.dart';
import '../../../core/widgets/athar_section_header.dart';
import '../../../core/widgets/athar_status.dart';
import '../../../core/widgets/under_development_view.dart';
import '../../../l10n/generated/app_localizations.dart';

/// قائمة «المزيد»: الخدمات خارج الشريط السفلي، في مجموعات منظمة.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final groups = <(String, List<(Key, IconData, String, String)>)>[
      (l10n.moreWorship, [
        (const Key('more-prayer'), Icons.mosque_rounded, l10n.prayerTitle, AppRoutes.prayer),
        (const Key('more-adhkar'), Icons.wb_twilight_rounded, l10n.adhkarTitle, AppRoutes.adhkar),
        (const Key('more-qibla'), Icons.explore_rounded, l10n.qiblaTitle, AppRoutes.qibla),
        (const Key('more-compass'), Icons.navigation_outlined, l10n.compassTitle, AppRoutes.compass),
        (const Key('more-calendar'), Icons.calendar_month_rounded, l10n.calendarTitle, AppRoutes.calendar),
      ]),
      (l10n.moreLearning, [
        (const Key('more-journeys'), Icons.route_rounded, l10n.journeysTitle, AppRoutes.journeys),
      ]),
      (l10n.morePersonal, [
        (const Key('more-library'), Icons.collections_bookmark_outlined, l10n.myLibraryTitle, AppRoutes.myLibrary),
        (const Key('more-settings'), Icons.settings_outlined, l10n.settingsTitle, AppRoutes.settings),
        (const Key('more-about'), Icons.info_outline_rounded, l10n.aboutTitle, AppRoutes.about),
      ]),
    ];
    return AtharPage(
      title: l10n.moreTitle,
      body: AtharListView(
        children: [
          Text(
            l10n.moreSubtitle,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          for (final (title, items) in groups) ...[
            AtharSectionHeader(title: title),
            for (final (key, icon, label, route) in items) ...[
              AtharFeatureCard(
                key: key,
                icon: icon,
                title: label,
                onTap: () => context.push(route),
              ),
              const SizedBox(height: AtharSpacing.sm),
            ],
          ],
        ],
      ),
    );
  }
}

class MyLibraryScreen extends StatelessWidget {
  const MyLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return UnderDevelopmentView(
      title: l10n.myLibraryTitle,
      phase: '3',
      icon: Icons.collections_bookmark_outlined,
      description: l10n.myLibraryDesc,
    );
  }
}

class JourneysScreen extends StatelessWidget {
  const JourneysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return UnderDevelopmentView(
      title: l10n.journeysTitle,
      phase: '5',
      icon: Icons.route_rounded,
      description: l10n.journeysDesc,
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final points = [
      (Icons.phone_android_rounded, l10n.privacyLocalFirst),
      (Icons.verified_user_outlined, l10n.privacyConsent),
      (Icons.block_rounded, l10n.privacyNoAds),
      (Icons.delete_outline_rounded, l10n.privacyDeletion),
    ];
    return AtharPage(
      title: l10n.privacyTitle,
      body: AtharListView(
        children: [
          AtharCard(
            color: theme.colorScheme.primaryContainer,
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: theme.colorScheme.onPrimaryContainer),
                const SizedBox(width: AtharSpacing.md),
                Expanded(
                  child: Text(
                    l10n.privacyCurrent,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                  ),
                ),
              ],
            ),
          ),
          AtharSectionHeader(title: l10n.privacySubtitle),
          AtharCard(
            padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
            child: Column(
              children: [
                for (final (icon, text) in points)
                  ListTile(leading: Icon(icon), title: Text(text)),
              ],
            ),
          ),
          const SizedBox(height: AtharSpacing.md),
          Text(
            l10n.privacyPolicyNote,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final principles = [
      l10n.principleQuran,
      l10n.principleSources,
      l10n.principleNotFatwa,
      l10n.principleNoRace,
    ];
    return AtharPage(
      title: l10n.aboutTitle,
      body: AtharListView(
        children: [
          AtharCard(
            gradient: AtharGradients.hero(theme.brightness),
            borderRadius: AtharRadius.hero,
            padding: const EdgeInsets.all(AtharSpacing.xl),
            child: Column(
              children: [
                AtharLogo(size: 72, semanticLabel: l10n.appTitle),
                const SizedBox(height: AtharSpacing.md),
                Text(
                  l10n.appTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white),
                ),
                Text(
                  l10n.appTagline,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                ),
                const SizedBox(height: AtharSpacing.sm),
                Text(
                  l10n.aboutVersion(AppInfo.version),
                  key: const Key('about-version'),
                  style: theme.textTheme.labelMedium
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.75)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          Text(l10n.aboutDescription, style: theme.textTheme.bodyLarge),
          AtharSectionHeader(title: l10n.aboutPrinciplesTitle),
          AtharCard(
            padding: const EdgeInsets.symmetric(vertical: AtharSpacing.sm),
            child: Column(
              children: [
                for (final p in principles)
                  ListTile(
                    leading: Icon(Icons.check_circle_outline_rounded, color: theme.colorScheme.primary),
                    title: Text(p),
                  ),
              ],
            ),
          ),
          AtharSectionHeader(title: l10n.aboutSourcesTitle),
          AtharCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.aboutSourcesBody, style: theme.textTheme.bodyMedium),
                const SizedBox(height: AtharSpacing.md),
                Text(l10n.aboutFonts, style: theme.textTheme.bodySmall),
                const SizedBox(height: AtharSpacing.sm),
                AtharStatusChip(label: l10n.plannedPhase('4')),
              ],
            ),
          ),
          const SizedBox(height: AtharSpacing.lg),
          Center(
            child: AtharPrimaryButton(
              key: const Key('show-licenses'),
              icon: Icons.description_outlined,
              label: l10n.aboutLicenses,
              onPressed: () => showLicensePage(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: AppInfo.version,
                applicationIcon: const Padding(
                  padding: EdgeInsets.all(AtharSpacing.md),
                  child: AtharLogo(size: 56),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
