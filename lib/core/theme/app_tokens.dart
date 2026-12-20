import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// المسافات الموحدة (شبكة 4dp).
abstract final class AtharSpacing {
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;

  /// الهامش الأفقي لمحتوى الصفحات.
  static const page = 20.0;
}

/// أنصاف أقطار الزوايا.
abstract final class AtharRadius {
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 28.0;
  static const pill = 999.0;

  static final card = BorderRadius.circular(lg);
  static final hero = BorderRadius.circular(xl);
}

/// أحجام العناصر.
abstract final class AtharSizes {
  /// أقل هدف لمس (Material / WCAG).
  static const minTouch = 48.0;
  static const iconSm = 18.0;
  static const icon = 24.0;
  static const iconLg = 32.0;
  static const iconXl = 48.0;
  static const featureIconBox = 44.0;
  static const logo = 40.0;
  static const maxContentWidth = 840.0;
}

/// نقاط التحول بين أحجام الشاشات.
abstract final class AtharBreakpoints {
  /// من هذا العرض فما فوق: NavigationRail بدل الشريط السفلي.
  static const medium = 600.0;

  /// من هذا العرض فما فوق: شريط جانبي موسع.
  static const expanded = 1200.0;
}

/// مدد الحركة.
abstract final class AtharDurations {
  static const fast = Duration(milliseconds: 150);
  static const medium = Duration(milliseconds: 250);
  static const slow = Duration(milliseconds: 400);

  /// الفاصل بين ظهور البطاقات المتتابعة.
  static const stagger = Duration(milliseconds: 50);
}

/// الظلال — خفيفة ومدروسة.
abstract final class AtharShadows {
  static List<BoxShadow> soft(Brightness b) => [
        BoxShadow(
          color: (b == Brightness.light ? AppColors.navy : Colors.black)
              .withValues(alpha: b == Brightness.light ? 0.06 : 0.30),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> hero(Brightness b) => [
        BoxShadow(
          color: (b == Brightness.light ? AppColors.emeraldDeep : Colors.black)
              .withValues(alpha: b == Brightness.light ? 0.22 : 0.40),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ];
}

/// التدرجات اللونية الهادئة.
abstract final class AtharGradients {
  /// خلفية الصفحات.
  static LinearGradient background(Brightness b) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: b == Brightness.light
            ? const [AppColors.ivory, AppColors.ivoryWarm]
            : const [AppColors.navy, AppColors.navyDeep],
      );

  /// البطاقات البارزة (الساعة، رؤوس الأقسام).
  static LinearGradient hero(Brightness b) => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: b == Brightness.light
            ? const [AppColors.emerald, AppColors.emeraldDeep, AppColors.navy]
            : const [AppColors.emeraldDeep, AppColors.navySurface, AppColors.navyDeep],
        stops: const [0.0, 0.55, 1.0],
      );
}
