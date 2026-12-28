import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// إحداثيات الكعبة المشرفة بالدرجات، كما في adhan-js (src/Qibla.ts، رخصة MIT،
/// © 2016 Batoul Apps). تتفق مع 21°25′21″N 39°49′34″E المنشورة ضمن أمتار.
const kaabaLatitude = 21.4225241;
const kaabaLongitude = 39.8261818;

/// متوسط نصف قطر الأرض (IUGG، من إهليلج GRS80) بالكيلومتر.
/// الحساب كروي: يختلف عن الإهليلجي حتى نحو 0.5% في المسافة (انظر المراجع في
/// test/fixtures/qibla/README.md).
const earthMeanRadiusKm = 6371.0088;

/// أقرب من هذا إلى الكعبة لا يفيد اتجاه محسوب من الإحداثيات.
const atKaabaKm = 1.0;

/// أبعد من هذا يصير الاتجاه شديد الحساسية لأي خطأ في الإحداثيات.
const directionSensitiveKm = 19000.0;

/// ثمانية اتجاهات تقريبية للعرض بالكلمات.
enum CompassPoint {
  north,
  northEast,
  east,
  southEast,
  south,
  southWest,
  west,
  northWest,
}

/// اتجاه القبلة والمسافة من نقطة، على كرة بالدائرة العظمى.
@immutable
class QiblaGeometry {
  const QiblaGeometry._({
    required this.latitude,
    required this.longitude,
    required this.bearing,
    required this.distanceKm,
  });

  /// يرمي [ArgumentError] لقيمة غير منتهية أو خارج ±90 / ±180.
  factory QiblaGeometry.of(double latitude, double longitude) {
    _checkCoordinates(latitude, longitude);
    return QiblaGeometry._(
      latitude: latitude,
      longitude: longitude,
      bearing: qiblaBearing(latitude, longitude),
      distanceKm: distanceToKaabaKm(latitude, longitude),
    );
  }

  final double latitude;
  final double longitude;

  /// من الشمال الحقيقي (لا المغناطيسي)، مع عقارب الساعة، في [0, 360).
  /// غير ذي معنى إذا [isAtKaaba] أو [isNearAntipode].
  final double bearing;
  final double distanceKm;

  bool get isAtKaaba => distanceKm < atKaabaKm;

  /// عند النقطة المقابلة للكعبة كل الاتجاهات دوائر عظمى إليها.
  bool get isNearAntipode =>
      distanceKm > math.pi * earthMeanRadiusKm - atKaabaKm;

  bool get isDirectionSensitive =>
      !isNearAntipode && distanceKm > directionSensitiveKm;

  CompassPoint get compassPoint => compassPointOf(bearing);
}

/// الاتجاه الابتدائي للدائرة العظمى نحو الكعبة، من الشمال الحقيقي مع عقارب
/// الساعة، في [0, 360). الصيغة نفسها في adhan-js (Spherical Trigonometry,
/// Todhunter، ص 50)، بصيغتها المعتادة:
/// θ = atan2(sinΔλ·cosφk, cosφ·sinφk − sinφ·cosφk·cosΔλ).
double qiblaBearing(double latitude, double longitude) {
  _checkCoordinates(latitude, longitude);
  final phi = _rad(latitude);
  final phiK = _rad(kaabaLatitude);
  final dLambda = _rad(kaabaLongitude - longitude);
  final y = math.sin(dLambda) * math.cos(phiK);
  final x =
      math.cos(phi) * math.sin(phiK) -
      math.sin(phi) * math.cos(phiK) * math.cos(dLambda);
  return _unwind(_deg(math.atan2(y, x)));
}

/// مسافة الدائرة العظمى إلى الكعبة بالكيلومتر (صيغة haversine).
double distanceToKaabaKm(double latitude, double longitude) {
  _checkCoordinates(latitude, longitude);
  final phi = _rad(latitude);
  final phiK = _rad(kaabaLatitude);
  final dPhi = phiK - phi;
  final dLambda = _rad(kaabaLongitude - longitude);
  final h =
      math.pow(math.sin(dPhi / 2), 2) +
      math.cos(phi) * math.cos(phiK) * math.pow(math.sin(dLambda / 2), 2);
  final c = 2 * math.asin(math.sqrt(h.clamp(0.0, 1.0)));
  return earthMeanRadiusKm * c;
}

/// أقرب الاتجاهات الثمانية؛ الحدود عند 22.5° + 45°·k تذهب إلى التالي.
CompassPoint compassPointOf(double bearing) {
  final index = ((_unwind(bearing) + 22.5) / 45).floor() % 8;
  return CompassPoint.values[index];
}

void _checkCoordinates(double latitude, double longitude) {
  if (!latitude.isFinite || latitude.abs() > 90) {
    throw ArgumentError.value(latitude, 'latitude', 'must be within ±90');
  }
  if (!longitude.isFinite || longitude.abs() > 180) {
    throw ArgumentError.value(longitude, 'longitude', 'must be within ±180');
  }
}

double _rad(double degrees) => degrees * math.pi / 180;
double _deg(double radians) => radians * 180 / math.pi;

double _unwind(double degrees) {
  final d = degrees % 360;
  return d < 0 ? d + 360 : d;
}
