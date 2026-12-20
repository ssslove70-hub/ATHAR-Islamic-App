import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/athar_logo.dart';
import '../../../core/widgets/athar_motion.dart';
import '../../../l10n/generated/app_localizations.dart';

/// الشاشة الافتتاحية داخل التطبيق: تلي شاشة النظام (Android 12+) مباشرة
/// بالخلفية نفسها، وتعرض الشعار والاسم والعبارة ثم تنتقل إلى الرئيسية.
///
/// تُدار المدة بـ [AnimationController] (لا Timer): تُرسم الإطارات حتى النهاية،
/// ولا يبقى مؤقت معلّق. مع «تقليل الحركة» تقصر المدة ولا تتحرك العناصر.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// مدة العرض المعتادة.
  static const duration = Duration(milliseconds: 1200);

  /// مدة العرض عند تفعيل «تقليل الحركة».
  static const reducedDuration = Duration(milliseconds: 300);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _controller.duration =
        reduceMotion(context) ? SplashScreen.reducedDuration : SplashScreen.duration;
    _controller.forward().whenComplete(() {
      if (mounted) context.go(AppRoutes.home);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final brightness = theme.brightness;
    final still = reduceMotion(context);
    // الظهور في أول 40% من المدة، ثم ثبات.
    final appear = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.4, curve: Curves.easeOutCubic),
    );

    Widget animated(Widget child) => still
        ? child
        : FadeTransition(
            opacity: appear,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.08), end: Offset.zero)
                  .animate(appear),
              child: child,
            ),
          );

    return Scaffold(
      key: const Key('splash-screen'),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AtharGradients.background(brightness)),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AtharSpacing.xxl),
              child: Semantics(
                container: true,
                label: '${l10n.appTitle}. ${l10n.appTagline}',
                child: ExcludeSemantics(
                  child: animated(
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AtharLogo(key: Key('splash-logo'), size: 96),
                        const SizedBox(height: AtharSpacing.xl),
                        Text(
                          l10n.appTitle,
                          key: const Key('splash-title'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontFamily: AtharFonts.naskh,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: AtharSpacing.sm),
                        Text(
                          l10n.appTagline,
                          key: const Key('splash-tagline'),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AtharSpacing.xxl),
                        SizedBox(
                          width: 72,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AtharRadius.pill),
                            child: AnimatedBuilder(
                              animation: _controller,
                              builder: (context, _) => LinearProgressIndicator(
                                value: _controller.value,
                                minHeight: 3,
                                color: AppColors.matteGold,
                                backgroundColor:
                                    AppColors.matteGold.withValues(alpha: 0.18),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
