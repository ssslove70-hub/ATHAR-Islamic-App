// موقع الشمس وأوقات عبورها وشروقها وغروبها، من معادلات
// Jean Meeus, «Astronomical Algorithms» (الطبعة الثانية، 1998).
//
// منقول إلى Dart من مكتبة adhan-js (رخصة MIT، © 2016 Batoul Apps)،
// مع تبسيط: لا ارتفاع للراصد عن الأفق، ولا معالجة للدائرة القطبية.
// نص الرخصة في assets/licenses/MIT-adhan-js.txt.
//
// حزمة adhan على pub.dev لا تعمل مع Dart 3، لذلك نُقلت الخوارزمية.
// تتحقق test/features/prayer/prayer_reference_test.dart من النتائج
// مقابل جداول رسمية منشورة.

import 'dart:math' as math;

double degreesToRadians(double degrees) => degrees * math.pi / 180.0;

double radiansToDegrees(double radians) => radians * 180.0 / math.pi;

double normalizeToScale(double value, double max) =>
    value - max * (value / max).floorToDouble();

double unwindAngle(double angle) => normalizeToScale(angle, 360.0);

double quadrantShiftAngle(double angle) {
  if (angle >= -180 && angle <= 180) return angle;
  return angle - 360 * (angle / 360).roundToDouble();
}

/// معادلات فلكية من Meeus. أرقام الصفحات من الطبعة الثانية.
abstract final class Astronomical {
  /// خط الطول الوسطي الهندسي للشمس (ص 163).
  static double meanSolarLongitude(double t) =>
      unwindAngle(280.4664567 + 36000.76983 * t + 0.0003032 * t * t);

  /// خط الطول الوسطي للقمر (ص 144).
  static double meanLunarLongitude(double t) =>
      unwindAngle(218.3165 + 481267.8813 * t);

  /// خط طول العقدة الصاعدة للقمر (ص 144).
  static double ascendingLunarNodeLongitude(double t) => unwindAngle(
    125.04452 - 1934.136261 * t + 0.0020708 * t * t + math.pow(t, 3) / 450000,
  );

  /// الشذوذ الوسطي للشمس (ص 163).
  static double meanSolarAnomaly(double t) =>
      unwindAngle(357.52911 + 35999.05029 * t - 0.0001537 * t * t);

  /// معادلة المركز للشمس (ص 164).
  static double solarEquationOfTheCenter(double t, double meanAnomaly) {
    final m = degreesToRadians(meanAnomaly);
    return (1.914602 - 0.004817 * t - 0.000014 * t * t) * math.sin(m) +
        (0.019993 - 0.000101 * t) * math.sin(2 * m) +
        0.000289 * math.sin(3 * m);
  }

  /// خط الطول الظاهري للشمس (ص 164).
  static double apparentSolarLongitude(double t, double meanLongitude) {
    final longitude =
        meanLongitude + solarEquationOfTheCenter(t, meanSolarAnomaly(t));
    final omega = 125.04 - 1934.136 * t;
    return unwindAngle(
      longitude - 0.00569 - 0.00478 * math.sin(degreesToRadians(omega)),
    );
  }

  /// الميل الوسطي لدائرة البروج (ص 147).
  static double meanObliquityOfTheEcliptic(double t) =>
      23.439291 -
      0.013004167 * t -
      0.0000001639 * t * t +
      0.0000005036 * math.pow(t, 3);

  /// الميل الظاهري لدائرة البروج (ص 165).
  static double apparentObliquityOfTheEcliptic(double t, double meanObliquity) {
    final o = 125.04 - 1934.136 * t;
    return meanObliquity + 0.00256 * math.cos(degreesToRadians(o));
  }

  /// الزمن النجمي الوسطي (ص 88).
  static double meanSiderealTime(double t) {
    final jd = t * 36525 + 2451545.0;
    return unwindAngle(
      280.46061837 +
          360.98564736629 * (jd - 2451545) +
          0.000387933 * t * t -
          math.pow(t, 3) / 38710000,
    );
  }

  /// الترنح في خط الطول (ص 144).
  static double nutationInLongitude(double l0, double lp, double omega) =>
      (-17.2 / 3600) * math.sin(degreesToRadians(omega)) -
      (1.32 / 3600) * math.sin(2 * degreesToRadians(l0)) -
      (0.23 / 3600) * math.sin(2 * degreesToRadians(lp)) +
      (0.21 / 3600) * math.sin(2 * degreesToRadians(omega));

  /// الترنح في الميل (ص 144).
  static double nutationInObliquity(double l0, double lp, double omega) =>
      (9.2 / 3600) * math.cos(degreesToRadians(omega)) +
      (0.57 / 3600) * math.cos(2 * degreesToRadians(l0)) +
      (0.1 / 3600) * math.cos(2 * degreesToRadians(lp)) -
      (0.09 / 3600) * math.cos(2 * degreesToRadians(omega));

  /// ارتفاع جرم سماوي (ص 93).
  static double altitudeOfCelestialBody(
    double latitude,
    double declination,
    double hourAngle,
  ) {
    final phi = degreesToRadians(latitude);
    final delta = degreesToRadians(declination);
    return radiansToDegrees(
      math.asin(
        math.sin(phi) * math.sin(delta) +
            math.cos(phi) *
                math.cos(delta) *
                math.cos(degreesToRadians(hourAngle)),
      ),
    );
  }

  /// العبور التقريبي الأقرب إلى [expected]، كسرًا من يوم UTC (ص 102).
  static double approximateTransit(
    double longitude,
    double siderealTime,
    double rightAscension,
    double expected,
  ) {
    final m0 = normalizeToScale(
      (rightAscension - longitude - siderealTime) / 360,
      1,
    );
    return m0 + (expected - m0).roundToDouble();
  }

  /// العبور المصحح بالساعات من 0h UTC (ص 102).
  static double correctedTransit(
    double m0,
    double longitude,
    double siderealTime,
    double rightAscension,
    double previousRightAscension,
    double nextRightAscension,
  ) {
    final theta = unwindAngle(siderealTime + 360.985647 * m0);
    final a = unwindAngle(
      interpolateAngles(
        rightAscension,
        previousRightAscension,
        nextRightAscension,
        m0,
      ),
    );
    final h = quadrantShiftAngle(theta + longitude - a);
    return (m0 - h / 360) * 24;
  }

  /// الوقت الذي تبلغ فيه الشمس الارتفاع [angle]، بالساعات من 0h UTC،
  /// أو NaN إن لم تبلغه في ذلك اليوم (ص 102–104). يُحل بطريقة نيوتن
  /// محصورة بين العبور والعبور السفلي، فتتقارب دائمًا.
  static double correctedHourAngle({
    required double m0,
    required double angle,
    required double latitude,
    required double longitude,
    required bool afterTransit,
    required double siderealTime,
    required double rightAscension,
    required double previousRightAscension,
    required double nextRightAscension,
    required double declination,
    required double previousDeclination,
    required double nextDeclination,
  }) {
    ({double h, double delta, double hourAngle}) altitudeAt(double m) {
      final theta = unwindAngle(siderealTime + 360.985647 * m);
      final a = unwindAngle(
        interpolateAngles(
          rightAscension,
          previousRightAscension,
          nextRightAscension,
          m,
        ),
      );
      final delta = interpolate(
        declination,
        previousDeclination,
        nextDeclination,
        m,
      );
      final hourAngle = theta + longitude - a;
      return (
        h: altitudeOfCelestialBody(latitude, delta, hourAngle),
        delta: delta,
        hourAngle: hourAngle,
      );
    }

    double transitAt(double m, double lng) =>
        correctedTransit(
          m,
          lng,
          siderealTime,
          rightAscension,
          previousRightAscension,
          nextRightAscension,
        ) /
        24;

    final transit = transitAt(m0, longitude);
    final lowerCulmination = transitAt(
      afterTransit ? transit + 0.5 : transit - 0.5,
      longitude + 180,
    );
    if (!(altitudeAt(transit).h > angle) ||
        !(altitudeAt(lowerCulmination).h < angle)) {
      return double.nan;
    }
    var lo = math.min(transit, lowerCulmination);
    var hi = math.max(transit, lowerCulmination);

    final cosH0 =
        (math.sin(degreesToRadians(angle)) -
            math.sin(degreesToRadians(latitude)) *
                math.sin(degreesToRadians(declination))) /
        (math.cos(degreesToRadians(latitude)) *
            math.cos(degreesToRadians(declination)));
    final h0 = radiansToDegrees(math.acos(cosH0));
    var m = afterTransit ? m0 + h0 / 360 : m0 - h0 / 360;
    if (!(m > lo && m < hi)) m = (lo + hi) / 2;

    var dm = hi - lo;
    var previousDm = dm;
    for (var i = 0; i < 100; i++) {
      final at = altitudeAt(m);
      final f = at.h - angle;
      if (f == 0) break;
      if ((f > 0) == afterTransit) {
        lo = m;
      } else {
        hi = m;
      }
      final slope =
          -360 *
          math.cos(degreesToRadians(at.delta)) *
          math.cos(degreesToRadians(latitude)) *
          math.sin(degreesToRadians(at.hourAngle));
      final leavesBracket =
          ((m - hi) * slope - f) * ((m - lo) * slope - f) >= 0;
      final tooSlow = (2 * f).abs() > (previousDm * slope).abs();
      previousDm = dm;
      if (leavesBracket || tooSlow) {
        dm = (hi - lo) / 2;
        m = lo + dm;
      } else {
        dm = -f / slope;
        m = m + dm;
      }
      if (dm.abs() < 1e-9) break;
    }
    return m * 24;
  }

  /// استيفاء من ثلاث قيم متساوية الأبعاد (ص 24).
  static double interpolate(double y2, double y1, double y3, double n) {
    final a = y2 - y1;
    final b = y3 - y2;
    return y2 + (n / 2) * (a + b + n * (b - a));
  }

  /// استيفاء زوايا مع مراعاة الالتفاف عند 360 (ص 24).
  static double interpolateAngles(double y2, double y1, double y3, double n) {
    final a = unwindAngle(y2 - y1);
    final b = unwindAngle(y3 - y2);
    return y2 + (n / 2) * (a + b + n * (b - a));
  }

  /// اليوم اليولياني لتاريخ ميلادي (ص 60).
  static double julianDay(int year, int month, int day, [double hours = 0]) {
    final y = month > 2 ? year : year - 1;
    final m = month > 2 ? month : month + 12;
    final d = day + hours / 24;
    final a = y ~/ 100;
    final b = 2 - a + a ~/ 4;
    final i0 = (365.25 * (y + 4716)).truncate();
    final i1 = (30.6001 * (m + 1)).truncate();
    return i0 + i1 + d + b - 1524.5;
  }

  /// القرن اليولياني من حقبة J2000 (ص 163).
  static double julianCentury(double julianDay) =>
      (julianDay - 2451545.0) / 36525;

  static bool isLeapYear(int year) =>
      year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);

  /// الأيام منذ الانقلاب الشتوي في نصف الكرة المعني، لطريقة لجنة رؤية الهلال.
  static int daysSinceSolstice(int dayOfYear, int year, double latitude) {
    final daysInYear = isLeapYear(year) ? 366 : 365;
    if (latitude >= 0) {
      var days = dayOfYear + 10;
      if (days >= daysInYear) days -= daysInYear;
      return days;
    }
    var days = dayOfYear - (isLeapYear(year) ? 173 : 172);
    if (days < 0) days += daysInYear;
    return days;
  }

  static double _seasonal(int dyy, double a, double b, double c, double d) {
    if (dyy < 91) return a + (b - a) / 91.0 * dyy;
    if (dyy < 137) return b + (c - b) / 46.0 * (dyy - 91);
    if (dyy < 183) return c + (d - c) / 46.0 * (dyy - 137);
    if (dyy < 229) return d + (c - d) / 46.0 * (dyy - 183);
    if (dyy < 275) return c + (b - c) / 46.0 * (dyy - 229);
    return b + (a - b) / 91.0 * (dyy - 275);
  }

  /// أبكر وقت للفجر عند لجنة رؤية الهلال: دقائق قبل الشروق حسب الموسم.
  static DateTime seasonAdjustedMorningTwilight(
    double latitude,
    int dayOfYear,
    int year,
    DateTime sunrise,
  ) {
    final lat = latitude.abs();
    final minutes = _seasonal(
      daysSinceSolstice(dayOfYear, year, latitude),
      75 + 28.65 / 55.0 * lat,
      75 + 19.44 / 55.0 * lat,
      75 + 32.74 / 55.0 * lat,
      75 + 48.1 / 55.0 * lat,
    );
    return sunrise.add(Duration(seconds: (minutes * -60.0).round()));
  }

  /// آخر وقت للعشاء عند لجنة رؤية الهلال: دقائق بعد الغروب حسب الموسم.
  static DateTime seasonAdjustedEveningTwilight(
    double latitude,
    int dayOfYear,
    int year,
    DateTime sunset,
    Shafaq shafaq,
  ) {
    final lat = latitude.abs();
    final (a, b, c, d) = switch (shafaq) {
      Shafaq.ahmer => (
        62 + 17.4 / 55.0 * lat,
        62 - 7.16 / 55.0 * lat,
        62 + 5.12 / 55.0 * lat,
        62 + 19.44 / 55.0 * lat,
      ),
      Shafaq.abyad => (
        75 + 25.6 / 55.0 * lat,
        75 + 7.16 / 55.0 * lat,
        75 + 36.84 / 55.0 * lat,
        75 + 81.84 / 55.0 * lat,
      ),
      Shafaq.general => (
        75 + 25.6 / 55.0 * lat,
        75 + 2.05 / 55.0 * lat,
        75 - 9.21 / 55.0 * lat,
        75 + 6.14 / 55.0 * lat,
      ),
    };
    final minutes = _seasonal(
      daysSinceSolstice(dayOfYear, year, latitude),
      a,
      b,
      c,
      d,
    );
    return sunset.add(Duration(seconds: (minutes * 60.0).round()));
  }
}

/// الشفق الذي تعتمده لجنة رؤية الهلال للعشاء.
enum Shafaq {
  /// مزيج من الأحمر والأبيض.
  general,

  /// الشفق الأحمر (الجمهور).
  ahmer,

  /// الشفق الأبيض (الحنفية).
  abyad,
}

/// إحداثيات الشمس الاستوائية لليوم اليولياني (ص 165 و88).
class SolarCoordinates {
  factory SolarCoordinates(double julianDay) {
    final t = Astronomical.julianCentury(julianDay);
    final l0 = Astronomical.meanSolarLongitude(t);
    final lp = Astronomical.meanLunarLongitude(t);
    final omega = Astronomical.ascendingLunarNodeLongitude(t);
    final lambda = degreesToRadians(Astronomical.apparentSolarLongitude(t, l0));
    final theta0 = Astronomical.meanSiderealTime(t);
    final dPsi = Astronomical.nutationInLongitude(l0, lp, omega);
    final dEpsilon = Astronomical.nutationInObliquity(l0, lp, omega);
    final epsilon0 = Astronomical.meanObliquityOfTheEcliptic(t);
    final epsilonApparent = degreesToRadians(
      Astronomical.apparentObliquityOfTheEcliptic(t, epsilon0),
    );
    return SolarCoordinates._(
      declination: radiansToDegrees(
        math.asin(math.sin(epsilonApparent) * math.sin(lambda)),
      ),
      rightAscension: unwindAngle(
        radiansToDegrees(
          math.atan2(
            math.cos(epsilonApparent) * math.sin(lambda),
            math.cos(lambda),
          ),
        ),
      ),
      apparentSiderealTime:
          theta0 + dPsi * math.cos(degreesToRadians(epsilon0 + dEpsilon)),
    );
  }

  const SolarCoordinates._({
    required this.declination,
    required this.rightAscension,
    required this.apparentSiderealTime,
  });

  /// الميل الاستوائي للشمس بالدرجات.
  final double declination;

  /// المطلع المستقيم للشمس بالدرجات.
  final double rightAscension;

  /// الزمن النجمي الظاهري بالدرجات.
  final double apparentSiderealTime;
}

const _msPerHour = 3600 * 1000;
const _msPerDay = 24 * _msPerHour;

/// عبور الشمس وشروقها وغروبها ليوم شمسي واحد في موقع.
/// الأوقات بالساعات من 0h UTC في يوم UTC الخاص بالعبور المتوقع.
class SolarTime {
  /// اليوم الشمسي لتاريخ مدني. الظهر المحلي يُقدَّر بخط الطول وحده
  /// (التوقيت الشمسي الوسطي)، فلا يعتمد على منطقة الجهاز الزمنية.
  factory SolarTime.forDate(
    int year,
    int month,
    int day, {
    required double latitude,
    required double longitude,
  }) {
    final noonUtc = DateTime.utc(year, month, day, 12).millisecondsSinceEpoch;
    final localNoon = noonUtc - longitude / 15 * _msPerHour;
    return SolarTime._(localNoon, latitude, longitude);
  }

  factory SolarTime._(
    double expectedTransit,
    double latitude,
    double longitude,
  ) {
    final startOfDay = (expectedTransit / _msPerDay).floor() * _msPerDay;
    final day = DateTime.fromMillisecondsSinceEpoch(startOfDay, isUtc: true);
    final expectedHours = (expectedTransit - startOfDay) / _msPerHour;
    final jd = Astronomical.julianDay(day.year, day.month, day.day);
    final solar = SolarCoordinates(jd);
    final prev = SolarCoordinates(jd - 1);
    final next = SolarCoordinates(jd + 1);

    double transitHours(double m0) => Astronomical.correctedTransit(
      m0,
      longitude,
      solar.apparentSiderealTime,
      solar.rightAscension,
      prev.rightAscension,
      next.rightAscension,
    );

    // العبور التقريبي قد يخطئ بثوانٍ، فيُصحح العبوران حول الوقت المتوقع
    // ويُختار الأقرب.
    var m0Before = Astronomical.approximateTransit(
      longitude,
      solar.apparentSiderealTime,
      solar.rightAscension,
      expectedHours / 24,
    );
    if (m0Before * 24 > expectedHours) m0Before -= 1;
    final m0After = m0Before + 1;
    final before = transitHours(m0Before);
    final after = transitHours(m0After);
    final useBefore =
        (before - expectedHours).abs() <= (after - expectedHours).abs();

    final partial = SolarTime._values(
      latitude: latitude,
      longitude: longitude,
      expectedTransit: expectedTransit,
      startOfDay: startOfDay,
      solar: solar,
      prevSolar: prev,
      nextSolar: next,
      approxTransit: useBefore ? m0Before : m0After,
      transit: useBefore ? before : after,
      sunrise: double.nan,
      sunset: double.nan,
    );
    // الارتفاع المعياري للشمس عند الشروق والغروب: الانكسار (34′)
    // ونصف القطر (16′) (ص 101).
    const solarAltitude = -50.0 / 60.0;
    return SolarTime._values(
      latitude: latitude,
      longitude: longitude,
      expectedTransit: expectedTransit,
      startOfDay: startOfDay,
      solar: solar,
      prevSolar: prev,
      nextSolar: next,
      approxTransit: partial.approxTransit,
      transit: partial.transit,
      sunrise: partial.hourAngle(solarAltitude, afterTransit: false),
      sunset: partial.hourAngle(solarAltitude, afterTransit: true),
    );
  }

  const SolarTime._values({
    required this.latitude,
    required this.longitude,
    required this.expectedTransit,
    required this.startOfDay,
    required this.solar,
    required this.prevSolar,
    required this.nextSolar,
    required this.approxTransit,
    required this.transit,
    required this.sunrise,
    required this.sunset,
  });

  final double latitude;
  final double longitude;
  final double expectedTransit;
  final int startOfDay;
  final SolarCoordinates solar;
  final SolarCoordinates prevSolar;
  final SolarCoordinates nextSolar;
  final double approxTransit;
  final double transit;
  final double sunrise;
  final double sunset;

  /// اليوم الشمسي التالي.
  SolarTime nextDay() => SolarTime._(
    startOfDay + transit * _msPerHour + _msPerDay,
    latitude,
    longitude,
  );

  /// السنة ورقم اليوم فيها بالتوقيت الشمسي المحلي.
  ({int year, int dayOfYear}) get localDate {
    final local = DateTime.fromMillisecondsSinceEpoch(
      (expectedTransit + longitude / 15 * _msPerHour).round(),
      isUtc: true,
    );
    final startOfYear = DateTime.utc(local.year);
    final dayOfYear =
        DateTime.utc(
          local.year,
          local.month,
          local.day,
        ).difference(startOfYear).inDays +
        1;
    return (year: local.year, dayOfYear: dayOfYear);
  }

  /// الوقت بعد [hours] ساعة من 0h UTC لهذا اليوم، مقطوعًا إلى الثانية،
  /// أو null إن كانت القيمة غير معرّفة.
  DateTime? utcDate(double hours) {
    if (!hours.isFinite) return null;
    final nearest = (hours * 3600).round();
    final seconds = hours < nearest / 3600 ? nearest - 1 : nearest;
    return DateTime.fromMillisecondsSinceEpoch(
      startOfDay + seconds * 1000,
      isUtc: true,
    );
  }

  double hourAngle(double angle, {required bool afterTransit}) =>
      Astronomical.correctedHourAngle(
        m0: approxTransit,
        angle: angle,
        latitude: latitude,
        longitude: longitude,
        afterTransit: afterTransit,
        siderealTime: solar.apparentSiderealTime,
        rightAscension: solar.rightAscension,
        previousRightAscension: prevSolar.rightAscension,
        nextRightAscension: nextSolar.rightAscension,
        declination: solar.declination,
        previousDeclination: prevSolar.declination,
        nextDeclination: nextSolar.declination,
      );

  /// وقت العصر: حين يبلغ ظل الشيء [shadowLength] مثله زائدًا ظل الزوال.
  double afternoon(double shadowLength) {
    final noonDeclination = Astronomical.interpolate(
      solar.declination,
      prevSolar.declination,
      nextSolar.declination,
      transit / 24,
    );
    final tangent = (latitude - noonDeclination).abs();
    final inverse = shadowLength + math.tan(degreesToRadians(tangent));
    final angle = radiansToDegrees(math.atan(1.0 / inverse));
    const solarAngularDiameter = 32.0 / 60.0;
    if (angle <= solarAngularDiameter / 2) return double.nan;
    final maxAltitude = Astronomical.altitudeOfCelestialBody(
      latitude,
      noonDeclination,
      0,
    );
    if (maxAltitude < angle) return double.nan;
    final result = hourAngle(angle, afterTransit: true);
    if (!(result > transit)) return double.nan;
    return result;
  }
}
