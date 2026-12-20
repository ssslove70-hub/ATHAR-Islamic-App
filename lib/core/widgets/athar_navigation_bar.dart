import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// وجهة تنقل مشتركة بين الشريط السفلي والشريط الجانبي.
class AtharDestination {
  const AtharDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// الشريط السفلي لأثر: أعلى بحد رقيق وظل خفيف، ومؤشر تحديد هادئ.
class AtharNavigationBar extends StatelessWidget {
  const AtharNavigationBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AtharDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
        boxShadow: AtharShadows.soft(scheme.brightness),
      ),
      child: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onSelected,
        animationDuration: AtharDurations.medium,
        destinations: [
          for (final d in destinations)
            NavigationDestination(
              icon: Icon(d.icon),
              selectedIcon: Icon(d.selectedIcon),
              label: d.label,
              tooltip: d.label,
            ),
        ],
      ),
    );
  }
}
