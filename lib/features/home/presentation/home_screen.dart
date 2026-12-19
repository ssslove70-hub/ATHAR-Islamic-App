import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../clock/presentation/clock_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const Key('open-settings'),
            tooltip: l10n.openSettings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(l10n.greeting, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            l10n.appTagline,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 16),
          const ClockCard(),
          const SizedBox(height: 24),
          Text(l10n.plannedTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          _PlannedTile(Icons.access_time, l10n.featurePrayerTimes, '9'),
          _PlannedTile(Icons.explore_outlined, l10n.featureQibla, '9'),
          _PlannedTile(Icons.menu_book_outlined, l10n.featureQuranWird, '4'),
          _PlannedTile(Icons.wb_sunny_outlined, l10n.featureDailyAdhkar, '6'),
          _PlannedTile(
            Icons.insights_outlined,
            l10n.featureMemorizationProgress,
            '5',
          ),
          _PlannedTile(Icons.forum_outlined, l10n.featureAssistant, '8'),
        ],
      ),
    );
  }
}

/// عنصر غير تفاعلي يوضح ميزة مخططة ومرحلتها — ليس زرًا وهميًا.
class _PlannedTile extends StatelessWidget {
  const _PlannedTile(this.icon, this.title, this.phase);

  final IconData icon;
  final String title;
  final String phase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon, color: theme.colorScheme.outline),
      title: Text(title),
      trailing: Chip(
        label: Text(l10n.plannedPhase(phase)),
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}
