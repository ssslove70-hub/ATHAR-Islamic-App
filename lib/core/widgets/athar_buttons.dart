import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// الزر الأساسي. يكون معطلًا بوضوح عندما [onPressed] = null.
class AtharPrimaryButton extends StatelessWidget {
  const AtharPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = icon == null
        ? FilledButton(onPressed: onPressed, child: Text(label))
        : FilledButton.icon(
            onPressed: onPressed,
            icon: Icon(icon, size: AtharSizes.iconSm + 2),
            label: Text(label),
          );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// زر أيقونة دائري بخلفية هادئة، مع تلميح إلزامي لقارئات الشاشة.
class AtharIconButton extends StatelessWidget {
  const AtharIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.onHero = false,
  });

  final IconData icon;
  final String tooltip;

  /// null يعني معطلًا (لميزة لم تُفعَّل بعد).
  final VoidCallback? onPressed;

  /// عند وضعه فوق خلفية متدرجة داكنة.
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = onHero ? Colors.white : scheme.onSurface;
    final bg = onHero
        ? Colors.white.withValues(alpha: 0.14)
        : scheme.surfaceContainerHigh.withValues(alpha: 0.7);
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        foregroundColor: fg,
        backgroundColor: bg,
        disabledForegroundColor: fg.withValues(alpha: 0.38),
        disabledBackgroundColor: bg.withValues(alpha: 0.5),
        minimumSize: const Size(AtharSizes.minTouch, AtharSizes.minTouch),
      ),
    );
  }
}
