import 'package:hijri/hijri_calendar.dart';

import '../domain/hijri_converter.dart';
import '../domain/hijri_date.dart';

/// تحويل وفق تقويم أم القرى باستخدام حزمة `hijri`
/// (المبنية على جداول R.H. van Gent لتقويم أم القرى).
class UmmAlQuraConverter implements HijriConverter {
  const UmmAlQuraConverter();

  /// نطاق بيانات أم القرى في الحزمة: 1 محرم 1356 هـ إلى نهاية 1500 هـ.
  static final DateTime minSupported = DateTime(1937, 3, 14);
  static final DateTime maxSupported = DateTime(2077, 11, 16);

  @override
  String get calendarId => 'umm_al_qura';

  @override
  HijriDate fromGregorian(DateTime date, {int adjustmentDays = 0}) {
    if (adjustmentDays.abs() > maxHijriAdjustmentDays) {
      throw ArgumentError.value(
        adjustmentDays,
        'adjustmentDays',
        'must be between -$maxHijriAdjustmentDays and $maxHijriAdjustmentDays',
      );
    }
    // نعمل على التاريخ المدني فقط، ونستعمل UTC لتفادي أثر التوقيت الصيفي.
    final civil = DateTime.utc(date.year, date.month, date.day)
        .add(Duration(days: adjustmentDays));
    final civilLocal = DateTime(civil.year, civil.month, civil.day);
    if (civilLocal.isBefore(minSupported) || civilLocal.isAfter(maxSupported)) {
      throw HijriOutOfRangeException(date);
    }
    final h = HijriCalendar.fromDate(civilLocal);
    return HijriDate(year: h.hYear, month: h.hMonth, day: h.hDay);
  }
}
