import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/prayer/domain/calculation_method.dart';
import 'package:athar/features/prayer/domain/high_latitude_rule.dart';
import 'package:athar/features/prayer/domain/madhab.dart';
import 'package:athar/features/prayer/domain/prayer_calculator.dart';
import 'package:athar/features/prayer/domain/prayer_times.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

// إحداثيات للاختبار فقط، لا تُعرض في التطبيق.
const _makkah = (lat: 21.427009, lon: 39.828685);
const _london = (lat: 51.507194, lon: -0.116711);
const _gaza = (lat: 31.5017, lon: 34.4668);
const _tromso = (lat: 69.6492, lon: 18.9553);

PrayerCalculator _calc(
  ({double lat, double lon}) at,
  CalculationMethod method, {
  AsrMadhab madhab = AsrMadhab.standard,
  HighLatitudeRule? rule,
  PrayerAdjustments adjustments = PrayerAdjustments.none,
}) => PrayerCalculator(
  latitude: at.lat,
  longitude: at.lon,
  method: method,
  madhab: madhab,
  highLatitudeRule: rule,
  adjustments: adjustments,
);

void main() {
  TimeZoneService.ensureInitialized();

  test('ترتيب الأوقات لكل طريقة طوال سنة 2026 في مكة وغزة', () {
    for (final at in [_makkah, _gaza]) {
      for (final method in CalculationMethod.values) {
        final calc = _calc(at, method);
        for (var d = 0; d < 365; d++) {
          final date = DateTime.utc(2026, 1, 1 + d);
          final t = calc.timesFor(date);
          expect(t, isNotNull, reason: '$method $date');
          final times = Prayer.values.map(t!.timeOf).toList();
          for (var i = 1; i < times.length; i++) {
            expect(
              times[i].difference(times[i - 1]).inMinutes,
              greaterThanOrEqualTo(5),
              reason: '$method $date ${Prayer.values[i]}',
            );
          }
          expect(t.isha.difference(t.fajr).inHours, lessThan(24));
          expect(times.every((x) => x.isUtc && x.second == 0), isTrue);
        }
      }
    }
  });

  test('العصر الحنفي بعد عصر الجمهور، وبقية الأوقات لا تتغير', () {
    for (var d = 0; d < 365; d += 7) {
      final date = DateTime.utc(2026, 1, 1 + d);
      final standard = _calc(_gaza, CalculationMethod.egyptian).timesFor(date)!;
      final hanafi = _calc(
        _gaza,
        CalculationMethod.egyptian,
        madhab: AsrMadhab.hanafi,
      ).timesFor(date)!;
      expect(hanafi.asr.difference(standard.asr).inMinutes, greaterThan(30));
      for (final p in Prayer.values.where((p) => p != Prayer.asr)) {
        expect(hanafi.timeOf(p), standard.timeOf(p), reason: '$p $date');
      }
    }
  });

  test('تعديلات المستخدم تُضاف بالدقيقة إلى كل وقت', () {
    final date = DateTime.utc(2026, 3, 1);
    final base = _calc(_makkah, CalculationMethod.ummAlQura).timesFor(date)!;
    const adjustments = PrayerAdjustments(
      fajr: 2,
      sunrise: -1,
      dhuhr: 3,
      asr: -4,
      maghrib: 1,
      isha: 30,
    );
    final adjusted = _calc(
      _makkah,
      CalculationMethod.ummAlQura,
      adjustments: adjustments,
    ).timesFor(date)!;
    expect(adjusted.fajr.difference(base.fajr).inMinutes, 2);
    expect(adjusted.sunrise.difference(base.sunrise).inMinutes, -1);
    expect(adjusted.dhuhr.difference(base.dhuhr).inMinutes, 3);
    expect(adjusted.asr.difference(base.asr).inMinutes, -4);
    expect(adjusted.maghrib.difference(base.maghrib).inMinutes, 1);
    expect(adjusted.isha.difference(base.isha).inMinutes, 30);
    // عشاء أم القرى بعد المغرب بـ 90 دقيقة دون رمضان التلقائي.
    expect(base.isha.difference(base.maghrib).inMinutes, 90);
  });

  test('تعديل يخل بالترتيب يُبطل اليوم كله ولا يُرجع أوقاتًا ناقصة', () {
    final t = _calc(
      _makkah,
      CalculationMethod.ummAlQura,
      adjustments: const PrayerAdjustments(fajr: 200),
    ).timesFor(DateTime.utc(2026, 3, 1));
    expect(t, isNull);
  });

  group('خطوط العرض العالية: لندن صيفًا', () {
    final date = DateTime.utc(2026, 6, 21);

    for (final rule in HighLatitudeRule.values) {
      test('$rule: الفجر والعشاء داخل الليل', () {
        final t = _calc(
          _london,
          CalculationMethod.muslimWorldLeague,
          rule: rule,
        ).timesFor(date)!;
        final night =
            _calc(_london, CalculationMethod.muslimWorldLeague, rule: rule)
                .timesFor(date.add(const Duration(days: 1)))!
                .sunrise
                .difference(t.maghrib);
        expect(
          t.sunrise.difference(t.fajr),
          lessThanOrEqualTo(night ~/ 2 + const Duration(minutes: 1)),
        );
        expect(
          t.isha.difference(t.maghrib),
          lessThanOrEqualTo(night ~/ 2 + const Duration(minutes: 1)),
        );
        // في قاعدة نصف الليل يقع العشاء وفجر الغد معًا عند منتصف الليل.
        final tomorrowFajr = _calc(
          _london,
          CalculationMethod.muslimWorldLeague,
          rule: rule,
        ).timesFor(date.add(const Duration(days: 1)))!.fajr;
        expect(t.isha.isAfter(tomorrowFajr), isFalse);
      });
    }

    test('سُبع الليل أقرب إلى الشروق والغروب من نصف الليل', () {
      final half = _calc(
        _london,
        CalculationMethod.muslimWorldLeague,
        rule: HighLatitudeRule.middleOfTheNight,
      ).timesFor(date)!;
      final seventh = _calc(
        _london,
        CalculationMethod.muslimWorldLeague,
        rule: HighLatitudeRule.seventhOfTheNight,
      ).timesFor(date)!;
      expect(seventh.fajr.isAfter(half.fajr), isTrue);
      expect(seventh.isha.isBefore(half.isha), isTrue);
    });

    test('القاعدة الموصى بها فوق خط العرض 48 هي سُبع الليل', () {
      expect(
        _calc(_london, CalculationMethod.muslimWorldLeague).highLatitudeRule,
        HighLatitudeRule.seventhOfTheNight,
      );
      expect(
        _calc(_gaza, CalculationMethod.muslimWorldLeague).highLatitudeRule,
        HighLatitudeRule.middleOfTheNight,
      );
    });
  });

  test(
    'داخل الدائرة القطبية حيث لا تغرب الشمس: لا أوقات بدل أوقات مستحيلة',
    () {
      final calc = _calc(_tromso, CalculationMethod.muslimWorldLeague);
      expect(calc.timesFor(DateTime.utc(2026, 6, 21)), isNull);
      expect(calc.timesFor(DateTime.utc(2026, 3, 21)), isNotNull);
    },
  );

  group('الحالي والقادم حول منتصف الليل (مكة، Asia/Riyadh)', () {
    final riyadh = tz.getLocation('Asia/Riyadh');
    final calc = _calc(_makkah, CalculationMethod.ummAlQura);
    final jan5 = DateTime.utc(2016, 1, 5);
    final jan4 = calc.timesFor(DateTime.utc(2016, 1, 4))!;
    final today = calc.timesFor(jan5)!;
    final jan6 = calc.timesFor(DateTime.utc(2016, 1, 6))!;

    test('بعد منتصف الليل: الحالي عشاء الأمس، والقادم فجر اليوم', () {
      final instant = tz.TZDateTime(riyadh, 2016, 1, 5, 0, 30).toUtc();
      final current = calc.currentAt(instant, localDate: jan5)!;
      final next = calc.nextAfter(instant, localDate: jan5)!;
      expect(current.prayer, Prayer.isha);
      expect(current.time, jan4.isha);
      expect(next.prayer, Prayer.fajr);
      expect(next.time, today.fajr);
      expect(tz.TZDateTime.from(next.time, riyadh).hour, 5);
      expect(tz.TZDateTime.from(next.time, riyadh).minute, 38);
    });

    test('قبيل منتصف الليل: الحالي عشاء اليوم، والقادم فجر الغد', () {
      final instant = tz.TZDateTime(riyadh, 2016, 1, 5, 23, 59).toUtc();
      final current = calc.currentAt(instant, localDate: jan5)!;
      final next = calc.nextAfter(instant, localDate: jan5)!;
      expect(current.prayer, Prayer.isha);
      expect(current.time, today.isha);
      expect(next.prayer, Prayer.fajr);
      expect(next.time, jan6.fajr);
    });

    test('عند لحظة دخول الوقت تمامًا يصير هو الحالي', () {
      final current = calc.currentAt(today.dhuhr, localDate: jan5)!;
      final next = calc.nextAfter(today.dhuhr, localDate: jan5)!;
      expect(current.prayer, Prayer.dhuhr);
      expect(next.prayer, Prayer.asr);
      expect(
        today.currentAt(today.fajr.subtract(const Duration(seconds: 1))),
        isNull,
      );
      expect(today.nextAt(today.isha), isNull);
    });
  });

  test('يوم تغيير التوقيت الصيفي في Asia/Gaza: الوقت المحلي يقفز ساعة، '
      'ولحظات UTC متصلة', () {
    final gaza = tz.getLocation('Asia/Gaza');
    final calc = _calc(_gaza, CalculationMethod.egyptian);
    var found = 0;
    for (var d = 1; d < 366; d++) {
      final before = DateTime.utc(2026, 1, d);
      final after = DateTime.utc(2026, 1, d + 1);
      final offsetBefore = tz.TZDateTime.from(
        DateTime.utc(2026, 1, d, 12),
        gaza,
      ).timeZoneOffset;
      final offsetAfter = tz.TZDateTime.from(
        DateTime.utc(2026, 1, d + 1, 12),
        gaza,
      ).timeZoneOffset;
      if (offsetBefore == offsetAfter) continue;
      found++;
      final a = calc.timesFor(before)!;
      final b = calc.timesFor(after)!;
      final shift = offsetAfter - offsetBefore;
      expect(shift.inMinutes.abs(), 60);
      // بتوقيت UTC يتغير الظهر بأقل من دقيقة بين يومين متتاليين.
      expect(
        b.dhuhr
            .difference(a.dhuhr.add(const Duration(days: 1)))
            .inSeconds
            .abs(),
        lessThanOrEqualTo(60),
      );
      // وبالتوقيت المحلي يتحرك بمقدار فرق التوقيت.
      final localA = TimeZoneService.inZone(a.dhuhr, 'Asia/Gaza');
      final localB = TimeZoneService.inZone(b.dhuhr, 'Asia/Gaza');
      final minutesA = localA.hour * 60 + localA.minute;
      final minutesB = localB.hour * 60 + localB.minute;
      expect(
        (minutesB - minutesA - shift.inMinutes).abs(),
        lessThanOrEqualTo(1),
      );
    }
    expect(found, 2, reason: 'Gaza changes clocks twice a year');
  });

  test('مدخلات خارج الحدود ترفض', () {
    expect(
      () => PrayerCalculator(
        latitude: 91,
        longitude: 0,
        method: CalculationMethod.muslimWorldLeague,
      ),
      throwsArgumentError,
    );
    expect(
      () => PrayerCalculator(
        latitude: 0,
        longitude: -180.5,
        method: CalculationMethod.muslimWorldLeague,
      ),
      throwsArgumentError,
    );
    expect(
      () => PrayerCalculator(
        latitude: double.nan,
        longitude: 0,
        method: CalculationMethod.muslimWorldLeague,
      ),
      throwsArgumentError,
    );
  });

  test('معرّفات الطرق فريدة ويُستعاد كل منها', () {
    final ids = CalculationMethod.values.map((m) => m.id).toSet();
    expect(ids.length, CalculationMethod.values.length);
    for (final m in CalculationMethod.values) {
      expect(CalculationMethod.byId(m.id), same(m));
    }
    expect(CalculationMethod.byId('unknown'), isNull);
  });
}
