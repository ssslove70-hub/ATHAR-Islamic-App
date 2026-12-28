// مقارنة محرك القبلة بمرجعين خارجيين. الملفات والمصادر في test/fixtures/qibla/.
// الحدود ثابتة ولا تُوسَّع لإنجاح الاختبار.
import 'dart:convert';
import 'dart:io';

import 'package:athar/features/qibla/domain/qibla_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

double _angleDiff(double a, double b) {
  final d = (a - b).abs() % 360;
  return d > 180 ? 360 - d : d;
}

Map<String, dynamic> _fixture(String name) =>
    jsonDecode(File('test/fixtures/qibla/$name').readAsStringSync())
        as Map<String, dynamic>;

List<Map<String, dynamic>> _cities(Map<String, dynamic> f) =>
    (f['cities'] as List).cast<Map<String, dynamic>>();

void main() {
  group('adhan-js (القيم المنشورة في اختبارهم)', () {
    final f = _fixture('adhan-js-qibla.json');

    test('الملف يحوي المدن الإحدى عشرة ونسبة المصدر', () {
      expect(_cities(f), hasLength(11));
      expect(f['source'], contains('aa94a4b4bc50d8e697ff5d98ca98873b38525cd3'));
    });

    for (final c in _cities(f)) {
      test('${c['name']}: فرق < 0.0005° (toBeCloseTo بثلاث منازل)', () {
        final b = qiblaBearing(
          (c['latitude'] as num).toDouble(),
          (c['longitude'] as num).toDouble(),
        );
        expect(c['precision_digits'], 3);
        expect(
          _angleDiff(b, (c['bearing'] as num).toDouble()),
          lessThan(0.0005),
        );
      });
    }
  });

  group('GeographicLib (WGS84، Karney 2013)', () {
    final f = _fixture('geographiclib-qibla.json');
    const maxBearingDiff = 0.3; // درجة
    const maxDistanceRel = 0.006; // 0.6%

    test('الملف يحوي 22 مدينة، والكعبة نفسها في المحرك', () {
      expect(_cities(f), hasLength(22));
      expect(f['kaaba'], {
        'latitude': kaabaLatitude,
        'longitude': kaabaLongitude,
      });
      expect(f['source'], startsWith('GeographicLib 2.1'));
    });

    test('كل مدينة: الاتجاه ≤ 0.3° والمسافة ≤ 0.6% عن الإهليلجي', () {
      var worstBearing = (name: '', diff: 0.0);
      var worstDistance = (name: '', rel: 0.0);
      final report = StringBuffer(
        'city | engine° | ref° | Δ° | engine km | ref km | Δ%\n',
      );
      for (final c in _cities(f)) {
        final name = c['name'] as String;
        final g = QiblaGeometry.of(
          (c['latitude'] as num).toDouble(),
          (c['longitude'] as num).toDouble(),
        );
        final refBearing = (c['bearing'] as num).toDouble();
        final refKm = (c['distance_km'] as num).toDouble();
        final db = _angleDiff(g.bearing, refBearing);
        final dr = (g.distanceKm - refKm).abs() / refKm;
        report.writeln(
          '$name | ${g.bearing.toStringAsFixed(3)} | '
          '${refBearing.toStringAsFixed(3)} | ${db.toStringAsFixed(3)} | '
          '${g.distanceKm.toStringAsFixed(1)} | ${refKm.toStringAsFixed(1)} | '
          '${(dr * 100).toStringAsFixed(3)}',
        );
        if (db > worstBearing.diff) worstBearing = (name: name, diff: db);
        if (dr > worstDistance.rel) worstDistance = (name: name, rel: dr);
        expect(db, lessThanOrEqualTo(maxBearingDiff), reason: name);
        expect(dr, lessThanOrEqualTo(maxDistanceRel), reason: name);
      }
      // ignore: avoid_print
      print(
        '$report'
        'worst bearing: ${worstBearing.name} ${worstBearing.diff.toStringAsFixed(4)}°; '
        'worst distance: ${worstDistance.name} '
        '${(worstDistance.rel * 100).toStringAsFixed(3)}%',
      );
    });

    test('المرجع ليس نسخة من المحرك: يختلف فعلًا في مدينة واحدة على الأقل', () {
      final differs = _cities(f).any((c) {
        final g = QiblaGeometry.of(
          (c['latitude'] as num).toDouble(),
          (c['longitude'] as num).toDouble(),
        );
        return _angleDiff(g.bearing, (c['bearing'] as num).toDouble()) > 0.01;
      });
      expect(differs, isTrue);
    });
  });
}
