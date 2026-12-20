import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// هل طلب المستخدم تقليل الحركة من إعدادات النظام؟
bool reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// ظهور ناعم (تلاشٍ وانزلاق خفيف) للبطاقات، مع تأخير متدرج حسب [index].
/// لا يستخدم مؤقتات؛ يحترم إعداد «تقليل الحركة».
class AtharFadeIn extends StatelessWidget {
  const AtharFadeIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    final delay = AtharDurations.stagger * index.clamp(0, 8);
    final total = AtharDurations.slow + delay;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}
