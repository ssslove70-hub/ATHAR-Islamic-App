// مقارنة الحساب بجداول رسمية منشورة. الملفات في test/fixtures/prayer/
// منسوخة دون تعديل من مستودع adhan-js (رخصة MIT)، وكل ملف يذكر مصدره
// الرسمي في حقل source. انظر test/fixtures/prayer/README.md.
//
// الهامش هو حقل variance في الملف (بالدقائق)، وإن غاب فالمطلوب تطابق الدقيقة،
// كما في اختبار adhan-js نفسه. لا يُوسَّع الهامش لإنجاح الاختبار.

import 'dart:convert';
import 'dart:io';

import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/prayer/domain/calculation_method.dart';
import 'package:athar/features/prayer/domain/high_latitude_rule.dart';
import 'package:athar/features/prayer/domain/madhab.dart';
import 'package:athar/features/prayer/domain/prayer_calculator.dart';
import 'package:athar/features/prayer/domain/prayer_times.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

const _methods = <String, CalculationMethod>{
  'MuslimWorldLeague': CalculationMethod.muslimWorldLeague,
  'Egyptian': CalculationMethod.egyptian,
  'Karachi': CalculationMethod.karachi,
  'UmmAlQura': CalculationMethod.ummAlQura,
  'Dubai': CalculationMethod.dubai,
  'MoonsightingCommittee': CalculationMethod.moonsightingCommittee,
  'NorthAmerica': CalculationMethod.northAmerica,
  'Kuwait': CalculationMethod.kuwait,
  'Qatar': CalculationMethod.qatar,
  'Singapore': CalculationMethod.singapore,
  'Turkey': CalculationMethod.turkey,
  'Tehran': CalculationMethod.tehran,
};

const _rules = <String, HighLatitudeRule>{
  'MiddleOfTheNight': HighLatitudeRule.middleOfTheNight,
  'SeventhOfTheNight': HighLatitudeRule.seventhOfTheNight,
  'TwilightAngle': HighLatitudeRule.twilightAngle,
};

/// '5:38 AM' في المنطقة [location] يوم [date] → لحظة UTC.
DateTime _parse(String date, String time, tz.Location location) {
  final match = RegExp(r'^(\d{1,2}):(\d{2}) (AM|PM)$').firstMatch(time);
  if (match == null) throw FormatException('bad time', time);
  var hour = int.parse(match[1]!) % 12;
  if (match[3] == 'PM') hour += 12;
  final d = DateTime.parse(date);
  return tz.TZDateTime(
    location,
    d.year,
    d.month,
    d.day,
    hour,
    int.parse(match[2]!),
  ).toUtc();
}

void main() {
  TimeZoneService.ensureInitialized();

  final files =
      Directory('test/fixtures/prayer')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('ملفات المرجع موجودة', () {
    expect(files.length, 8);
  });

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final params = data['params'] as Map<String, dynamic>;
    final rawSource = data['source'];
    final source = rawSource is List
        ? rawSource.cast<String>()
        : [rawSource as String];
    final variance = (data['variance'] as num?)?.toInt() ?? 0;
    final times = (data['times'] as List).cast<Map<String, dynamic>>();

    test('$name: ${times.length} يومًا ضمن ±$variance دقيقة '
        '(${source.first})', () {
      final method = _methods[params['method']];
      expect(method, isNotNull, reason: 'unknown method ${params['method']}');
      final calculator = PrayerCalculator(
        latitude: (params['latitude'] as num).toDouble(),
        longitude: (params['longitude'] as num).toDouble(),
        method: method!,
        madhab: params['madhab'] == 'Hanafi'
            ? AsrMadhab.hanafi
            : AsrMadhab.standard,
        highLatitudeRule: _rules[params['highLatitudeRule']],
      );
      final location = tz.getLocation(params['timezone'] as String);

      final failures = <String>[];
      var checked = 0;
      for (final day in times) {
        final date = day['date'] as String;
        final result = calculator.timesFor(DateTime.parse(date));
        if (result == null) {
          failures.add('$date: no times');
          continue;
        }
        for (final prayer in Prayer.values) {
          final expected = _parse(date, day[prayer.name] as String, location);
          final actual = result.timeOf(prayer);
          final diff = actual.difference(expected).inSeconds.abs();
          checked++;
          if (diff > variance * 60) {
            failures.add(
              '$date ${prayer.name}: expected ${day[prayer.name]}, '
              'got ${tz.TZDateTime.from(actual, location)} '
              '(${actual.difference(expected).inSeconds}s)',
            );
          }
        }
      }
      expect(checked, times.length * 6);
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
}
