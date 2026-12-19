import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/settings/presentation/settings_controller.dart';
import '../theme/app_typography.dart';

/// نص حديث أو نص علمي طويل، بالخط الذي اختاره المستخدم (Amiri افتراضيًا
/// أو Noto Naskh Arabic)، وبارتفاع سطر يُبقي التشكيل واضحًا. المحاذاة
/// الافتراضية إلى بداية السطر: Flutter لا يمد الحروف (الكشيدة) عند الضبط،
/// فيوسّع المسافات بين الكلمات ويضعف القراءة مع تكبير الخط.
///
/// يعرض النص كما هو حرفًا بحرف: لا يضيف تشكيلًا ولا يحذفه ولا يغيّره.
/// لا يُستخدم للنص القرآني (انظر docs/FONTS-POLICY.md).
class AtharScholarlyText extends ConsumerWidget {
  const AtharScholarlyText(
    this.text, {
    super.key,
    this.kind = ContentKind.scholarly,
    this.style,
    this.textAlign = TextAlign.start,
  }) : assert(
          kind == ContentKind.hadith || kind == ContentKind.scholarly,
          'AtharScholarlyText للأحاديث والنصوص العلمية فقط',
        );

  final String text;
  final ContentKind kind;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final font = ref.watch(settingsProvider.select((s) => s.scholarlyFont));
    final base = style ?? Theme.of(context).textTheme.bodyLarge;
    final family = AtharFonts.familyFor(kind, scholarly: font);
    return Text(
      text,
      textAlign: textAlign,
      style: base?.copyWith(
        fontFamily: family,
        fontSize: (base.fontSize ?? 16) * AtharFonts.scholarlySizeFactor(family),
        height: AtharFonts.scholarlyLineHeight,
      ),
    );
  }
}
