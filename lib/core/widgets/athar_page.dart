import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// هيكل صفحة موحد: خلفية متدرجة هادئة، ومحتوى بعرض أقصى مريح على اللوحي.
class AtharPage extends StatelessWidget {
  const AtharPage({
    super.key,
    required this.body,
    this.title,
    this.actions,
  });

  final Widget body;

  /// عند تمريره يظهر شريط علوي (مع زر رجوع تلقائي في الصفحات المدفوعة).
  final String? title;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: title == null ? null : AppBar(title: Text(title!), actions: actions),
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: AtharGradients.background(brightness)),
        child: SafeArea(top: title == null, bottom: false, child: body),
      ),
    );
  }
}

/// يحصر المحتوى في عرض أقصى ويوسّطه على الشاشات الكبيرة.
class AtharContentWidth extends StatelessWidget {
  const AtharContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AtharSizes.maxContentWidth),
          child: child,
        ),
      );
}

/// قائمة صفحة قياسية: هوامش موحدة + عرض أقصى + ظهور متدرج.
class AtharListView extends StatelessWidget {
  const AtharListView({super.key, required this.children, this.padding});

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => ListView(
        padding: padding ??
            const EdgeInsets.fromLTRB(
              AtharSpacing.page,
              AtharSpacing.sm,
              AtharSpacing.page,
              AtharSpacing.xxl,
            ),
        children: [
          for (final c in children) AtharContentWidth(child: c),
        ],
      );
}
