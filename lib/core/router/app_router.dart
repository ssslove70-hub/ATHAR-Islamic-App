import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/assistant/presentation/assistant_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/memorization/presentation/memorization_screen.dart';
import '../../features/quran/presentation/quran_screen.dart';
import '../../features/sciences/presentation/sciences_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../l10n/generated/app_localizations.dart';

abstract final class AppRoutes {
  static const home = '/home';
  static const quran = '/quran';
  static const memorization = '/memorization';
  static const sciences = '/sciences';
  static const assistant = '/assistant';
  static const settings = '/settings';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          _branch(AppRoutes.home, const HomeScreen()),
          _branch(AppRoutes.quran, const QuranScreen()),
          _branch(AppRoutes.memorization, const MemorizationScreen()),
          _branch(AppRoutes.sciences, const SciencesScreen()),
          _branch(AppRoutes.assistant, const AssistantScreen()),
        ],
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(String path, Widget screen) => StatefulShellBranch(
      routes: [GoRoute(path: path, builder: (context, state) => screen)],
    );

/// الإطار الرئيسي: الشريط السفلي للهواتف، والشريط الجانبي للأجهزة اللوحية.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const tabletBreakpoint = 600.0;

  void _go(int index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = <(IconData, IconData, String)>[
      (Icons.home_outlined, Icons.home, l10n.navHome),
      (Icons.menu_book_outlined, Icons.menu_book, l10n.navQuran),
      (Icons.auto_stories_outlined, Icons.auto_stories, l10n.navMemorization),
      (Icons.school_outlined, Icons.school, l10n.navSciences),
      (Icons.forum_outlined, Icons.forum, l10n.navAssistant),
    ];
    final isTablet = MediaQuery.sizeOf(context).width >= tabletBreakpoint;

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _go,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final (icon, selected, label) in items)
                  NavigationRailDestination(
                    icon: Icon(icon),
                    selectedIcon: Icon(selected),
                    label: Text(label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        key: const Key('bottom-nav'),
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _go,
        destinations: [
          for (final (icon, selected, label) in items)
            NavigationDestination(
              icon: Icon(icon),
              selectedIcon: Icon(selected),
              label: label,
            ),
        ],
      ),
    );
  }
}
