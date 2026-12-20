import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../theme/app_tokens.dart';
import '../widgets/athar_logo.dart';
import '../widgets/athar_navigation_bar.dart';
import 'app_routes.dart';

/// الإطار الرئيسي: الشريط السفلي للهواتف، والشريط الجانبي للأجهزة اللوحية.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// للتوافق مع الاختبارات السابقة.
  static const tabletBreakpoint = AtharBreakpoints.medium;

  void _go(int index) => navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );

  static List<AtharDestination> destinations(AppLocalizations l10n) => [
        AtharDestination(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: l10n.navHome),
        AtharDestination(icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded, label: l10n.navQuran),
        AtharDestination(icon: Icons.auto_stories_outlined, selectedIcon: Icons.auto_stories_rounded, label: l10n.navMemorization),
        AtharDestination(icon: Icons.school_outlined, selectedIcon: Icons.school_rounded, label: l10n.navSciences),
        AtharDestination(icon: Icons.forum_outlined, selectedIcon: Icons.forum_rounded, label: l10n.navAssistantShort),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = destinations(l10n);
    final width = MediaQuery.sizeOf(context).width;

    if (width >= AtharBreakpoints.medium) {
      final extended = width >= AtharBreakpoints.expanded;
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              extended: extended,
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _go,
              labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: AtharSpacing.lg),
                child: AtharLogo(semanticLabel: l10n.appTitle),
              ),
              trailing: Padding(
                padding: const EdgeInsets.only(top: AtharSpacing.lg),
                child: IconButton(
                  key: const Key('rail-more'),
                  tooltip: l10n.moreTitle,
                  icon: const Icon(Icons.apps_rounded),
                  onPressed: () => context.push(AppRoutes.more),
                ),
              ),
              destinations: [
                for (final d in items)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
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
      bottomNavigationBar: AtharNavigationBar(
        key: const Key('bottom-nav'),
        destinations: items,
        selectedIndex: navigationShell.currentIndex,
        onSelected: _go,
      ),
    );
  }
}

/// حاوية الفروع: تحفظ حالة كل تبويب، وتُظهر التبويب المختار بتلاشٍ ناعم.
class FadingBranchContainer extends StatefulWidget {
  const FadingBranchContainer({
    super.key,
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<FadingBranchContainer> createState() => _FadingBranchContainerState();
}

class _FadingBranchContainerState extends State<FadingBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AtharDurations.medium,
    value: 1,
  );
  late final Animation<double> _opacity =
      CurvedAnimation(parent: _controller, curve: Curves.easeOut);

  @override
  void didUpdateWidget(covariant FadingBranchContainer old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (reduce) {
        _controller.value = 1;
      } else {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          Offstage(
            offstage: i != widget.currentIndex,
            child: TickerMode(
              enabled: i == widget.currentIndex,
              // البنية ثابتة لكل فرع حتى لا يُعاد إنشاء Navigator ويضيع موضعه.
              child: FadeTransition(
                opacity: i == widget.currentIndex ? _opacity : kAlwaysCompleteAnimation,
                child: widget.children[i],
              ),
            ),
          ),
      ],
    );
  }
}
