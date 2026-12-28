import 'dart:math' as math;

import 'package:athar/features/qibla/domain/qibla_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

/// نصف القطر المتوسط R₁ = (2a + b) / 3 من محوري إهليلج GRS80 المنشورين
/// (a = 6,378,137 م، b = 6,356,752.314140 م)، مستقل عن ثابت المحرك.
const _r = (2 * 6378137.0 + 6356752.314140) / 3 / 1000;

/// مسافة بفرق نسبي ≤ 1e-8 (0.2 مم على 20,000 كم): يتسع لتقريب R إلى 0.1 م فقط.
Matcher _km(double expected) => closeTo(expected, expected.abs() * 1e-8 + 1e-9);

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;

/// أصغر فرق زاوي بين اتجاهين، في [0, 180].
double angleDiff(double a, double b) {
  final d = (a - b).abs() % 360;
  return d > 180 ? 360 - d : d;
}

/// تنفيذ ثانٍ مستقل بالمتجهات ثلاثية الأبعاد (n-vector)، لا يشارك المحرك أي
/// صيغة: الاتجاه من إسقاط اتجاه الكعبة على المستوى المماس شمالًا وشرقًا.
({double bearing, double distanceKm}) nVector(
  double lat,
  double lon, {
  double kLat = kaabaLatitude,
  double kLon = kaabaLongitude,
}) {
  List<double> unit(double la, double lo) => [
    math.cos(_rad(la)) * math.cos(_rad(lo)),
    math.cos(_rad(la)) * math.sin(_rad(lo)),
    math.sin(_rad(la)),
  ];
  double dot(List<double> u, List<double> v) =>
      u[0] * v[0] + u[1] * v[1] + u[2] * v[2];
  List<double> cross(List<double> u, List<double> v) => [
    u[1] * v[2] - u[2] * v[1],
    u[2] * v[0] - u[0] * v[2],
    u[0] * v[1] - u[1] * v[0],
  ];
  final a = unit(lat, lon);
  final b = unit(kLat, kLon);
  final north = [
    -math.sin(_rad(lat)) * math.cos(_rad(lon)),
    -math.sin(_rad(lat)) * math.sin(_rad(lon)),
    math.cos(_rad(lat)),
  ];
  final east = [-math.sin(_rad(lon)), math.cos(_rad(lon)), 0.0];
  final ab = dot(a, b);
  final toward = [for (var i = 0; i < 3; i++) b[i] - ab * a[i]];
  final bearing =
      (_deg(math.atan2(dot(toward, east), dot(toward, north))) + 360) % 360;
  final c = cross(a, b);
  final distance = _r * math.atan2(math.sqrt(dot(c, c)), ab);
  return (bearing: bearing, distanceKm: distance);
}

void main() {
  test('نصف قطر المحرك هو R₁ لـ GRS80 مقرّبًا إلى 0.1 م', () {
    expect(earthMeanRadiusKm, closeTo(_r, 0.0001));
  });

  group('حالات مغلقة الصيغة', () {
    test('نقطة شمال مكة على خط طولها: الاتجاه جنوب (180°)', () {
      expect(qiblaBearing(40, kaabaLongitude), closeTo(180, 1e-9));
      expect(qiblaBearing(89, kaabaLongitude), closeTo(180, 1e-9));
    });

    test('نقطة جنوب مكة على خط طولها: الاتجاه شمال (0°)', () {
      expect(angleDiff(qiblaBearing(-10, kaabaLongitude), 0), lessThan(1e-9));
      expect(angleDiff(qiblaBearing(0, kaabaLongitude), 0), lessThan(1e-9));
    });

    test('القطبان على خط طول مكة: 180° من الشمالي و0° من الجنوبي', () {
      expect(qiblaBearing(90, kaabaLongitude), closeTo(180, 1e-9));
      expect(angleDiff(qiblaBearing(-90, kaabaLongitude), 0), lessThan(1e-9));
    });

    test('خط الاستواء بفرق طول ±90°: 90° − φk و270° + φk', () {
      // φ = 0 وΔλ = ±90°: y = ±cosφk وx = sinφk، فالزاوية = ±(90° − φk).
      expect(
        qiblaBearing(0, kaabaLongitude - 90),
        closeTo(90 - kaabaLatitude, 1e-9),
      );
      expect(
        qiblaBearing(0, kaabaLongitude + 90),
        closeTo(270 + kaabaLatitude, 1e-9),
      );
    });

    test('مسافة القطب الشمالي = (90° − φk)·R بالراديان', () {
      expect(distanceToKaabaKm(90, 0), _km(_rad(90 - kaabaLatitude) * _r));
    });

    test('مسافة القطب الجنوبي = (90° + φk)·R بالراديان', () {
      expect(distanceToKaabaKm(-90, 123), _km(_rad(90 + kaabaLatitude) * _r));
    });

    test('مسافة خط الاستواء بفرق طول 90° = ربع محيط الدائرة العظمى', () {
      expect(distanceToKaabaKm(0, kaabaLongitude + 90), _km(math.pi / 2 * _r));
    });

    test('مسافة النقطة المقابلة = πR، والكعبة نفسها = 0', () {
      expect(
        distanceToKaabaKm(-kaabaLatitude, kaabaLongitude - 180),
        _km(math.pi * _r),
      );
      expect(distanceToKaabaKm(kaabaLatitude, kaabaLongitude), 0);
    });
  });

  group('تنفيذ مستقل بالمتجهات على شبكة عالمية كل 10°', () {
    test('الاتجاه يطابق بفرق ≤ 1e-9°، والمسافة بفرق نسبي ≤ 1e-8', () {
      var checked = 0;
      var worstBearing = 0.0;
      for (var lat = -80; lat <= 80; lat += 10) {
        for (var lon = -180; lon <= 180; lon += 10) {
          final ref = nVector(lat.toDouble(), lon.toDouble());
          final g = QiblaGeometry.of(lat.toDouble(), lon.toDouble());
          expect(g.distanceKm, _km(ref.distanceKm), reason: '$lat,$lon');
          if (g.isAtKaaba || g.isNearAntipode) continue;
          final d = angleDiff(g.bearing, ref.bearing);
          worstBearing = math.max(worstBearing, d);
          expect(d, lessThan(1e-9), reason: '$lat,$lon');
          checked++;
        }
      }
      expect(checked, 17 * 37);
      // ignore: avoid_print
      print(
        'n-vector grid: $checked points, worst bearing diff $worstBearing°',
      );
    });

    test('نقاط عشوائية ثابتة البذرة تطابق أيضًا', () {
      final rnd = math.Random(20261227);
      for (var i = 0; i < 2000; i++) {
        final lat = rnd.nextDouble() * 178 - 89;
        final lon = rnd.nextDouble() * 360 - 180;
        final g = QiblaGeometry.of(lat, lon);
        if (g.isAtKaaba || g.isNearAntipode) continue;
        final ref = nVector(lat, lon);
        expect(
          angleDiff(g.bearing, ref.bearing),
          lessThan(1e-8),
          reason: '$lat,$lon',
        );
        expect(g.distanceKm, _km(ref.distanceKm));
      }
    });
  });

  group('الحالات القصوى والمدخلات', () {
    test('الاتجاه دائمًا في [0, 360)', () {
      for (var lon = -180; lon <= 180; lon += 1) {
        for (final lat in [-89.0, -45.0, 0.0, 45.0, 89.0]) {
          final b = qiblaBearing(lat, lon.toDouble());
          expect(b, greaterThanOrEqualTo(0));
          expect(b, lessThan(360));
        }
      }
    });

    test('خط الطول 180 و−180 نقطة واحدة', () {
      for (final lat in [-60.0, 0.0, 35.0]) {
        expect(
          angleDiff(qiblaBearing(lat, 180), qiblaBearing(lat, -180)),
          lessThan(1e-9),
        );
        expect(distanceToKaabaKm(lat, 180), _km(distanceToKaabaKm(lat, -180)));
      }
    });

    test('قيم غير صالحة ترمي ArgumentError في كل دالة', () {
      for (final (lat, lon) in [
        (90.0001, 0.0),
        (-91.0, 0.0),
        (0.0, 180.0001),
        (0.0, -181.0),
        (double.nan, 0.0),
        (0.0, double.infinity),
      ]) {
        expect(() => qiblaBearing(lat, lon), throwsArgumentError);
        expect(() => distanceToKaabaKm(lat, lon), throwsArgumentError);
        expect(() => QiblaGeometry.of(lat, lon), throwsArgumentError);
      }
    });

    test('عند الكعبة وقربها (أقل من 1 كم): isAtKaaba', () {
      expect(QiblaGeometry.of(kaabaLatitude, kaabaLongitude).isAtKaaba, isTrue);
      expect(QiblaGeometry.of(21.4270, 39.8287).isAtKaaba, isTrue);
      final jeddah = QiblaGeometry.of(21.5433, 39.1728);
      expect(jeddah.isAtKaaba, isFalse);
      expect(jeddah.isNearAntipode, isFalse);
      expect(jeddah.isDirectionSensitive, isFalse);
    });

    test('عند النقطة المقابلة: isNearAntipode وليس «حساسًا» فقط', () {
      final g = QiblaGeometry.of(-kaabaLatitude, kaabaLongitude - 180);
      expect(g.isNearAntipode, isTrue);
      expect(g.isDirectionSensitive, isFalse);
      expect(g.isAtKaaba, isFalse);
    });

    test('بين 19,000 كم والنقطة المقابلة: isDirectionSensitive', () {
      final g = QiblaGeometry.of(-kaabaLatitude, kaabaLongitude - 180 + 8);
      expect(g.distanceKm, greaterThan(directionSensitiveKm));
      expect(g.isNearAntipode, isFalse);
      expect(g.isDirectionSensitive, isTrue);
    });

    test('حساسية الإحداثيات: إزاحة الكعبة 100 م تغيّر زاوية لندن < 0.01°', () {
      // 100 م شمالًا ≈ 0.0009° عرض.
      final shifted = nVector(51.5074, -0.1278, kLat: kaabaLatitude + 0.0009);
      expect(
        angleDiff(qiblaBearing(51.5074, -0.1278), shifted.bearing),
        lessThan(0.01),
      );
    });

    test(
      'تقريب الحفظ لأربع منازل: < 0.01° لمسافة ≥ 50 كم، < 0.001° لـ ≥ 1000 كم',
      () {
        final rnd = math.Random(4);
        for (var i = 0; i < 3000; i++) {
          final lat = rnd.nextDouble() * 170 - 85;
          final lon = rnd.nextDouble() * 360 - 180;
          final g = QiblaGeometry.of(lat, lon);
          if (g.distanceKm < 50 || g.isNearAntipode || g.isDirectionSensitive) {
            continue;
          }
          final rounded = QiblaGeometry.of(
            double.parse(lat.toStringAsFixed(4)),
            double.parse(lon.toStringAsFixed(4)),
          );
          final d = angleDiff(g.bearing, rounded.bearing);
          expect(
            d,
            lessThan(g.distanceKm >= 1000 ? 0.001 : 0.01),
            reason: '$lat,$lon',
          );
        }
      },
    );
  });

  group('الاتجاهات الثمانية', () {
    test('المراكز والحدود', () {
      final cases = <double, CompassPoint>{
        0.0: CompassPoint.north,
        22.49: CompassPoint.north,
        22.5: CompassPoint.northEast,
        45.0: CompassPoint.northEast,
        90.0: CompassPoint.east,
        135.0: CompassPoint.southEast,
        180.0: CompassPoint.south,
        225.0: CompassPoint.southWest,
        270.0: CompassPoint.west,
        315.0: CompassPoint.northWest,
        337.49: CompassPoint.northWest,
        337.5: CompassPoint.north,
        359.99: CompassPoint.north,
        360.0: CompassPoint.north,
        -45.0: CompassPoint.northWest,
      };
      cases.forEach((bearing, point) {
        expect(compassPointOf(bearing), point, reason: '$bearing');
      });
    });

    test('أمثلة: لندن جنوب شرق (119°)، وجاكرتا شمال غرب (295°)', () {
      expect(
        QiblaGeometry.of(51.5074, -0.1278).compassPoint,
        CompassPoint.southEast,
      );
      expect(
        QiblaGeometry.of(-6.2088, 106.8456).compassPoint,
        CompassPoint.northWest,
      );
    });
  });
}
