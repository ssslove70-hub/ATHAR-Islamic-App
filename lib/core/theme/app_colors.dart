import 'package:material_ui/material_ui.dart';

/// ألوان هوية أثر. انظر docs/UI-UX.md §2.
abstract final class AppColors {
  /// الأخضر الزمردي — اللون الأساسي.
  static const emerald = Color(0xFF0F6B5C);

  /// زمردي أعمق لتدرجات البطاقات البارزة.
  static const emeraldDeep = Color(0xFF0A4F44);

  /// زمردي فاتح للوضع الليلي (تباين أعلى على الخلفيات الداكنة).
  static const emeraldLight = Color(0xFF4FB8A3);

  /// الكحلي العميق.
  static const navy = Color(0xFF14213D);

  /// كحلي أعمق لخلفية الوضع الليلي.
  static const navyDeep = Color(0xFF0E1830);

  /// كحلي أفتح قليلًا لأسطح الوضع الليلي.
  static const navySurface = Color(0xFF1C2B4D);

  /// الذهبي المطفي — للزخرفة والحدود والأيقونات، لا للنص الصغير على العاجي.
  static const matteGold = Color(0xFFB8975A);

  /// ذهبي فاتح للنصوص الصغيرة فوق التدرجات الداكنة (تباين AA).
  static const goldLight = Color(0xFFF0DDB2);

  /// ذهبي داكن للنصوص على الخلفيات الفاتحة (تباين AA).
  static const goldText = Color(0xFF7A5F2E);

  /// الأبيض العاجي.
  static const ivory = Color(0xFFFAF7F0);

  /// عاجي أدفأ لتدرج الخلفية.
  static const ivoryWarm = Color(0xFFF3EEE2);

  /// الرمادي الهادئ.
  static const calmGray = Color(0xFF8A8F98);

  /// رمادي أغمق للنصوص الثانوية على الفاتح (تباين AA).
  static const calmGrayText = Color(0xFF5C616B);
}
