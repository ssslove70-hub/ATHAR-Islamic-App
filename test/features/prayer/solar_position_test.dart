// قيم منشورة في Jean Meeus, «Astronomical Algorithms» (الطبعة الثانية)،
// وجدول المرصد البحري الأمريكي (USNO) لرالي في 12 يوليو 2015.
// الهامش نصف الخانة العشرية الأخيرة المنشورة.

import 'package:athar/features/prayer/domain/solar_position.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher _digits(double value, int places) =>
    closeTo(value, 0.5 * 1 / _pow10(places));

double _pow10(int n) => List.filled(n, 10.0).fold(1.0, (a, b) => a * b);

void main() {
  group('اليوم اليولياني (ص 60–61)', () {
    test('حقبة J2000: 2000-01-01 12h', () {
      expect(Astronomical.julianDay(2000, 1, 1, 12), 2451545.0);
    });

    test('مثال 7.a: 1957-10-04.81', () {
      expect(
        Astronomical.julianDay(1957, 10, 4, 0.81 * 24),
        _digits(2436116.31, 6),
      );
    });
  });

  test('إحداثيات الشمس، مثال 25.a: 1992-10-13 0h (ص 165)', () {
    final jd = Astronomical.julianDay(1992, 10, 13);
    final t = Astronomical.julianCentury(jd);
    final l0 = Astronomical.meanSolarLongitude(t);
    final e0 = Astronomical.meanObliquityOfTheEcliptic(t);
    final m = Astronomical.meanSolarAnomaly(t);
    final solar = SolarCoordinates(jd);

    expect(t, _digits(-0.072183436, 9));
    expect(l0, _digits(201.80720, 4));
    expect(e0, _digits(23.44023, 4));
    expect(
      Astronomical.apparentObliquityOfTheEcliptic(t, e0),
      _digits(23.43999, 4),
    );
    expect(m, _digits(278.99397, 4));
    expect(Astronomical.solarEquationOfTheCenter(t, m), _digits(-1.89732, 4));
    expect(Astronomical.apparentSolarLongitude(t, l0), _digits(199.90895, 4));
    expect(solar.declination, _digits(-7.78507, 4));
    expect(solar.rightAscension, _digits(198.38083, 4));
  });

  test('الزمن النجمي والترنح، مثالا 12.a و22.a: 1987-04-10 0h (ص 88 و148)', () {
    final jd = Astronomical.julianDay(1987, 4, 10);
    final t = Astronomical.julianCentury(jd);
    final l0 = Astronomical.meanSolarLongitude(t);
    final lp = Astronomical.meanLunarLongitude(t);
    final omega = Astronomical.ascendingLunarNodeLongitude(t);
    final e0 = Astronomical.meanObliquityOfTheEcliptic(t);
    final dE = Astronomical.nutationInObliquity(l0, lp, omega);

    expect(Astronomical.meanSiderealTime(t), _digits(197.693195, 5));
    expect(
      SolarCoordinates(jd).apparentSiderealTime,
      _digits(197.6922295833, 3),
    );
    expect(omega, _digits(11.2531, 3));
    expect(
      Astronomical.nutationInLongitude(l0, lp, omega),
      _digits(-0.0010522, 3),
    );
    expect(dE, _digits(0.0026230556, 4));
    expect(e0, _digits(23.4409463889, 5));
    expect(e0 + dE, _digits(23.4435694444, 4));
  });

  test('ارتفاع جرم سماوي، مثال 13.b (ص 95)', () {
    const phi = 38 + 55 / 60 + 17.0 / 3600;
    const delta = -6 - 43 / 60 - 11.61 / 3600;
    expect(
      Astronomical.altitudeOfCelestialBody(phi, delta, 64.352133),
      _digits(15.1249, 3),
    );
  });

  test('العبور والشروق، مثال 15.a: بوسطن (ص 103)', () {
    const longitude = -71.0833;
    const theta = 177.74208;
    const a1 = 40.68021;
    const a2 = 41.73129;
    const a3 = 42.78204;
    final m0 = Astronomical.approximateTransit(
      longitude,
      theta,
      a2,
      (12.0 - longitude / 15.0) / 24.0,
    );
    expect(m0, _digits(0.81965, 4));
    expect(
      Astronomical.correctedTransit(m0, longitude, theta, a2, a1, a3) / 24,
      _digits(0.8198, 4),
    );
    final rise = Astronomical.correctedHourAngle(
      m0: m0,
      angle: -0.5667,
      latitude: 42.3333,
      longitude: longitude,
      afterTransit: false,
      siderealTime: theta,
      rightAscension: a2,
      previousRightAscension: a1,
      nextRightAscension: a3,
      declination: 18.44092,
      previousDeclination: 18.04761,
      nextDeclination: 18.82742,
    );
    expect(rise / 24, _digits(0.51766, 4));
  });

  test('شروق رالي وغروبها مقابل جدول USNO، 2015-07-12', () {
    final solar = SolarTime.forDate(
      2015,
      7,
      12,
      latitude: 35 + 47 / 60,
      longitude: -78 - 39 / 60,
    );
    String utc(double hours) {
      final t = solar.utcDate(hours)!;
      final minutes = (t.millisecondsSinceEpoch / 60000).round();
      return DateTime.fromMillisecondsSinceEpoch(
        minutes * 60000,
        isUtc: true,
      ).toIso8601String();
    }

    expect(
      utc(solar.hourAngle(-6, afterTransit: false)),
      '2015-07-12T09:38:00.000Z',
    );
    expect(utc(solar.sunrise), '2015-07-12T10:08:00.000Z');
    expect(utc(solar.transit), '2015-07-12T17:20:00.000Z');
    expect(utc(solar.sunset), '2015-07-13T00:32:00.000Z');
    expect(
      utc(solar.hourAngle(-6, afterTransit: true)),
      '2015-07-13T01:02:00.000Z',
    );
    expect(solar.hourAngle(-36, afterTransit: true), isNaN);
    expect(solar.utcDate(double.nan), isNull);
  });

  test('الأيام منذ الانقلاب: شمال الكرة وجنوبها والسنة الكبيسة', () {
    expect(Astronomical.daysSinceSolstice(1, 2015, 51), 11);
    expect(Astronomical.daysSinceSolstice(360, 2015, 51), 5);
    expect(Astronomical.daysSinceSolstice(173, 2016, -33), 0);
    expect(Astronomical.daysSinceSolstice(172, 2015, -33), 0);
    expect(Astronomical.daysSinceSolstice(1, 2015, -33), 194);
  });
}
