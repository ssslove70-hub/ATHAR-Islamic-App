import 'package:material_ui/material_ui.dart';

/// ألوان هوية أثر. انظر docs/UI-UX.md §2.
abstract final class AppColors {
  /// الأخضر الزمردي — اللون الأساسي.
  static const emerald = Color(0xFF0F6B5C);

  /// زمردي فاتح للوضع الليلي (تباين أعلى على الخلفيات الداكنة).
  static const emeraldLight = Color(0xFF4FB8A3);

  /// الكحلي العميق.
  static const navy = Color(0xFF14213D);

  /// كحلي أفتح قليلًا لأسطح الوضع الليلي.
  static const navySurface = Color(0xFF1C2B4D);

  /// الذهبي المطفي.
  static const matteGold = Color(0xFFB8975A);

  /// الأبيض العاجي.
  static const ivory = Color(0xFFFAF7F0);

  /// الرمادي الهادئ.
  static const calmGray = Color(0xFF8A8F98);
}
