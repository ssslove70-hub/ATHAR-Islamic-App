import 'dart:math' as math;

import 'package:athar/features/clock/data/umm_al_qura_converter.dart';
import 'package:athar/features/clock/domain/hijri_converter.dart';
import 'package:athar/features/clock/domain/month_calendar.dart';
import 'package:athar/features/clock/presentation/analog_clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calendar = MonthCalendar(UmmAlQuraConverter());

  group('MonthCalendar — الشهر الهجري (أم القرى)', () {
    test('رمضان 1445: 30 يومًا من 11 مارس إلى 9 أبريل 2024', () {
      final days = calendar.hijriMonthOf(DateTime(2024, 3, 20));
      expect(days, hasLength(30));
      expect(days.first.gregorian, DateTime(2024, 3, 11));
      expect(days.last.gregorian, DateTime(2024, 4, 9));
      expect(days.first.hijri.day, 1);
      expect(days.every((d) => d.hijri.month == 9 && d.hijri.year == 1445), isTrue);
    });

    test('شوال 1445 يبدأ 10 أبريل 2024 (29 يومًا)', () {
      final days = calendar.hijriMonthOf(DateTime(2024, 4, 10));
      expect(days.first.gregorian, DateTime(2024, 4, 10));
      expect(days.first.hijri.month, 10);
      expect(days, hasLength(29));
    });

    test('التعديل +1 يزيح بداية الشهر يومًا للخلف', () {
      final days = calendar.hijriMonthOf(DateTime(2024, 3, 20), adjustmentDays: 1);
      expect(days.first.gregorian, DateTime(2024, 3, 10));
    });

    test('الأيام متتالية بلا فجوات', () {
      final days = calendar.hijriMonthOf(DateTime(2024, 3, 20));
      for (var i = 1; i < days.length; i++) {
        expect(days[i].hijri.day, days[i - 1].hijri.day + 1);
      }
    });

    test('خارج نطاق البيانات يرمي HijriOutOfRangeException', () {
      expect(() => calendar.hijriMonthOf(DateTime(1900)),
          throwsA(isA<HijriOutOfRangeException>()));
    });
  });

  group('MonthCalendar — الشهر الميلادي', () {
    test('عدد الأيام بما فيها السنة الكبيسة', () {
      expect(MonthCalendar.gregorianMonthOf(DateTime(2024, 2, 5)), hasLength(29));
      expect(MonthCalendar.gregorianMonthOf(DateTime(2023, 2, 5)), hasLength(28));
      expect(MonthCalendar.gregorianMonthOf(DateTime(2024, 3, 1)), hasLength(31));
      expect(MonthCalendar.gregorianMonthOf(DateTime(2024, 12, 31)), hasLength(31));
    });

    test('الخانات الفارغة قبل أول يوم حسب بداية الأسبوع', () {
      // 1 مارس 2024 يوم جمعة.
      final first = DateTime(2024, 3, 1);
      expect(MonthCalendar.leadingBlanks(first, 0), 5); // الأحد أولًا
      expect(MonthCalendar.leadingBlanks(first, 6), 6); // السبت أولًا
      expect(MonthCalendar.leadingBlanks(first, 1), 4); // الاثنين أولًا
      // 1 سبتمبر 2024 يوم أحد.
      expect(MonthCalendar.leadingBlanks(DateTime(2024, 9, 1), 0), 0);
      expect(MonthCalendar.leadingBlanks(DateTime(2024, 9, 1), 6), 1);
    });
  });

  group('AnalogClockPainter — زوايا العقارب', () {
    test('12:00:00 كل العقارب للأعلى', () {
      expect(AnalogClockPainter.hourAngle(12, 0), 0);
      expect(AnalogClockPainter.minuteAngle(0, 0), 0);
      expect(AnalogClockPainter.secondAngle(0), 0);
    });

    test('3:00 ربع دورة، و 6:30 بين السادسة والسابعة', () {
      expect(AnalogClockPainter.hourAngle(15, 0), closeTo(math.pi / 2, 1e-9));
      expect(AnalogClockPainter.hourAngle(6, 30), closeTo(math.pi + math.pi / 12, 1e-9));
      expect(AnalogClockPainter.minuteAngle(30, 0), closeTo(math.pi, 1e-9));
      expect(AnalogClockPainter.secondAngle(45), closeTo(1.5 * math.pi, 1e-9));
    });
  });
}
