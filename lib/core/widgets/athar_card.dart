import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// البطاقة الأساسية في أثر: زوايا ناعمة، حد رقيق، ظل خفيف، وتفاعل لمس اختياري.
class AtharCard extends StatelessWidget {
  const AtharCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(AtharSpacing.lg),
    this.gradient,
    this.color,
    this.borderRadius,
    this.elevated = true,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  /// عند تمريره تصبح البطاقة «بارزة» بلا حد.
  final Gradient? gradient;
  final Color? color;
  final BorderRadius? borderRadius;
  final bool elevated;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = borderRadius ?? AtharRadius.card;
    final isLight = scheme.brightness == Brightness.light;
    final background = color ??
        (isLight ? scheme.surfaceContainerLowest : scheme.surfaceContainer);
    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? background : null,
        gradient: gradient,
        borderRadius: radius,
        border: gradient == null ? Border.all(color: scheme.outlineVariant) : null,
        boxShadow: elevated
            ? (gradient == null
                ? AtharShadows.soft(scheme.brightness)
                : AtharShadows.hero(scheme.brightness))
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (semanticLabel == null) return card;
    return Semantics(label: semanticLabel, button: onTap != null, child: card);
  }
}
