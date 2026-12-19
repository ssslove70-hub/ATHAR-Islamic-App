import 'package:material_ui/material_ui.dart';

/// نوع المحتوى المعروض، ومنه يُحدَّد الخط (docs/FONTS-POLICY.md).
enum ContentKind {
  /// القوائم والأزرار والإعدادات وعناصر التنقل.
  ui,

  /// العناوين ذات الطابع التراثي.
  heritageTitle,

  /// الأحاديث النبوية وشروحها.
  hadith,

  /// النصوص العلمية الطويلة في العلوم الشرعية.
  scholarly,

  /// النص القرآني: خط عثماني متخصص فقط، ولا يتبع تفضيل المستخدم.
  quran,
}

/// خط النصوص العلمية والأحاديث الذي يختاره المستخدم.
enum ScholarlyFont { amiri, naskh }

/// الخطوط العربية المضمّنة محليًا (انظر assets/fonts/README.md).
abstract final class AtharFonts {
  /// نصوص الواجهة.
  static const sans = 'NotoSansArabic';

  /// العناوين والتاريخ الهجري — طابع عربي أصيل.
  static const naskh = 'NotoNaskhArabic';

  /// الأحاديث والنصوص العلمية الطويلة. لا يُستخدم للمصحف.
  static const amiri = 'Amiri';

  /// كل الخطوط المضمّنة. لا يوجد بينها خط قرآني بعد: يُضاف خط عثماني
  /// متخصص في المرحلة 4 مع نص Tanzil بعد اعتماد ترخيصه.
  static const bundled = {sans, naskh, amiri};

  /// ارتفاع السطر في النصوص المشكولة الطويلة، ليبقى التشكيل واضحًا.
  static const scholarlyLineHeight = 1.9;

  /// Amiri أصغر بصريًا من Noto Naskh بالحجم الاسمي نفسه (ارتفاع حروفه أقل)،
  /// فيُكبَّر بهذا المعامل ليتساوى الخطان في الوضوح.
  static double scholarlySizeFactor(String family) => family == amiri ? 1.2 : 1.0;

  /// الخط المناسب لنوع المحتوى.
  ///
  /// [scholarly] تفضيل المستخدم، ويؤثر في [ContentKind.hadith] و
  /// [ContentKind.scholarly] فقط. أما [ContentKind.quran] فيرمي خطأ
  /// إلى أن يُضمَّن خط قرآني متخصص، حتى لا يُعرض المصحف بخط غير متخصص.
  static String familyFor(
    ContentKind kind, {
    ScholarlyFont scholarly = ScholarlyFont.amiri,
  }) {
    return switch (kind) {
      ContentKind.ui => sans,
      ContentKind.heritageTitle => naskh,
      ContentKind.hadith || ContentKind.scholarly => switch (scholarly) {
          ScholarlyFont.amiri => amiri,
          ScholarlyFont.naskh => naskh,
        },
      ContentKind.quran => throw UnsupportedError(
          'لا يوجد خط قرآني متخصص مضمّن بعد (المرحلة 4). '
          'لا يُعرض النص القرآني بخط Amiri أو Noto.',
        ),
    };
  }

  static TextTheme textTheme(TextTheme base, Color onSurface) {
    final t = base.apply(
      fontFamily: sans,
      bodyColor: onSurface,
      displayColor: onSurface,
    );
    TextStyle? naskh(TextStyle? s, FontWeight w) =>
        s?.copyWith(fontFamily: AtharFonts.naskh, fontWeight: w);
    return t.copyWith(
      displayLarge: naskh(t.displayLarge, FontWeight.w700),
      displayMedium: naskh(t.displayMedium, FontWeight.w700),
      displaySmall: naskh(t.displaySmall, FontWeight.w700),
      headlineLarge: naskh(t.headlineLarge, FontWeight.w700),
      headlineMedium: naskh(t.headlineMedium, FontWeight.w700),
      headlineSmall: naskh(t.headlineSmall, FontWeight.w700),
      titleLarge: t.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: t.titleMedium?.copyWith(fontWeight: FontWeight.w500),
      titleSmall: t.titleSmall?.copyWith(fontWeight: FontWeight.w500),
      bodyLarge: t.bodyLarge?.copyWith(height: 1.6),
      bodyMedium: t.bodyMedium?.copyWith(height: 1.6),
      bodySmall: t.bodySmall?.copyWith(height: 1.5),
      labelLarge: t.labelLarge?.copyWith(fontWeight: FontWeight.w500),
    );
  }
}
