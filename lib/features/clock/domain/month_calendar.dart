import 'hijri_converter.dart';
import 'hijri_date.dart';

/// يوم واحد في عرض الشهر: التاريخ الميلادي المدني والهجري المقابل.
class CalendarDay {
  const CalendarDay({required this.gregorian, required this.hijri});

  /// تاريخ مدني (السنة/الشهر/اليوم فقط).
  final DateTime gregorian;
  final HijriDate hijri;
}

/// حساب أيام الشهر الهجري والميلادي — منطق نطاق نقي قابل للاختبار.
class MonthCalendar {
  const MonthCalendar(this.converter);

  final HijriConverter converter;

  /// أيام الشهر الهجري الذي يقع فيه [date]، مرتبة من اليوم الأول.
  /// يعتمد على [converter] نفسه (أم القرى افتراضيًا) مع [adjustmentDays].
  /// يرمي [HijriOutOfRangeException] خارج نطاق البيانات.
  List<CalendarDay> hijriMonthOf(DateTime date, {int adjustmentDays = 0}) {
    HijriDate h(DateTime d) =>
        converter.fromGregorian(d, adjustmentDays: adjustmentDays);

    var cursor = DateTime.utc(date.year, date.month, date.day);
    final target = h(cursor);
    // الرجوع إلى أول الشهر (الشهر الهجري لا يتجاوز 30 يومًا).
    cursor = cursor.subtract(Duration(days: target.day - 1));
    final days = <CalendarDay>[];
    for (var i = 0; i < 31; i++) {
      final d = cursor.add(Duration(days: i));
      final hd = h(d);
      if (hd.month != target.month || hd.year != target.year) break;
      days.add(CalendarDay(gregorian: DateTime(d.year, d.month, d.day), hijri: hd));
    }
    return days;
  }

  /// أيام الشهر الميلادي الذي يقع فيه [date].
  static List<DateTime> gregorianMonthOf(DateTime date) {
    final count = DateTime.utc(date.year, date.month + 1, 0).day;
    return [for (var d = 1; d <= count; d++) DateTime(date.year, date.month, d)];
  }

  /// عدد الخانات الفارغة قبل أول يوم في شبكة تبدأ بـ [firstDayOfWeekIndex]
  /// (0 = الأحد، كما في MaterialLocalizations).
  static int leadingBlanks(DateTime first, int firstDayOfWeekIndex) =>
      (first.weekday % 7 - firstDayOfWeekIndex + 7) % 7;
}
