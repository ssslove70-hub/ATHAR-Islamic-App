import 'package:material_ui/material_ui.dart';

/// الخطوط العربية المضمّنة محليًا (انظر assets/fonts/README.md).
abstract final class AtharFonts {
  /// نصوص الواجهة.
  static const sans = 'NotoSansArabic';

  /// العناوين والتاريخ الهجري — طابع عربي أصيل.
  static const naskh = 'NotoNaskhArabic';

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
