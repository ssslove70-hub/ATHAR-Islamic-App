import 'package:athar/features/clock/data/umm_al_qura_converter.dart';
import 'package:athar/features/clock/domain/hijri_converter.dart';
import 'package:athar/features/clock/domain/hijri_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const converter = UmmAlQuraConverter();

  group('UmmAlQuraConverter — تواريخ مرجعية معلنة لتقويم أم القرى', () {
    // مراجع: بدايات أشهر معلنة وفق تقويم أم القرى.
    final references = <DateTime, HijriDate>{
      DateTime(2024, 3, 11): const HijriDate(year: 1445, month: 9, day: 1),
      DateTime(2024, 4, 10): const HijriDate(year: 1445, month: 10, day: 1),
      DateTime(2024, 7, 7): const HijriDate(year: 1446, month: 1, day: 1),
      DateTime(2023, 7, 19): const HijriDate(year: 1445, month: 1, day: 1),
    };

    references.forEach((gregorian, expected) {
      test('$gregorian → $expected', () {
        expect(converter.fromGregorian(gregorian), expected);
      });
    });

    test('يتجاهل الساعة ويعتمد التاريخ المدني فقط', () {
      expect(
        converter.fromGregorian(DateTime(2024, 3, 11, 23, 59, 59)),
        const HijriDate(year: 1445, month: 9, day: 1),
      );
    });

    test('ينتقل الشهر بين آخر يوم وأول يوم', () {
      final lastOfShaban = converter.fromGregorian(DateTime(2024, 3, 10));
      expect(lastOfShaban.year, 1445);
      expect(lastOfShaban.month, 8);
      expect(lastOfShaban.day, anyOf(29, 30));
    });
  });

  group('التعديل اليدوي ±1', () {
    test('+1 يقدّم التاريخ يومًا', () {
      expect(
        converter.fromGregorian(DateTime(2024, 3, 10), adjustmentDays: 1),
        const HijriDate(year: 1445, month: 9, day: 1),
      );
    });

    test('-1 يؤخر التاريخ يومًا', () {
      expect(
        converter.fromGregorian(DateTime(2024, 3, 12), adjustmentDays: -1),
        const HijriDate(year: 1445, month: 9, day: 1),
      );
    });

    test('يرفض تعديلًا أكبر من يوم', () {
      expect(
        () => converter.fromGregorian(DateTime(2024, 3, 12), adjustmentDays: 2),
        throwsArgumentError,
      );
    });
  });

  group('نطاق البيانات', () {
    test('يرمي HijriOutOfRangeException قبل بداية البيانات', () {
      expect(
        () => converter.fromGregorian(DateTime(1900)),
        throwsA(isA<HijriOutOfRangeException>()),
      );
    });

    test('يرمي HijriOutOfRangeException بعد نهاية البيانات', () {
      expect(
        () => converter.fromGregorian(DateTime(2100)),
        throwsA(isA<HijriOutOfRangeException>()),
      );
    });

    test('حدود النطاق صالحة', () {
      expect(
        converter.fromGregorian(UmmAlQuraConverter.minSupported),
        const HijriDate(year: 1356, month: 1, day: 1),
      );
      expect(
        converter.fromGregorian(UmmAlQuraConverter.maxSupported).year,
        1500,
      );
    });
  });

  test('أسماء الأشهر', () {
    expect(hijriMonthName(9, 'ar'), 'رمضان');
    expect(hijriMonthName(1, 'en'), 'Muharram');
    expect(hijriMonthNamesAr, hasLength(12));
    expect(hijriMonthNamesEn, hasLength(12));
  });
}
