import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/prayer/data/prayer_settings_codec.dart';
import 'package:athar/features/prayer/domain/calculation_method.dart';
import 'package:athar/features/prayer/domain/high_latitude_rule.dart';
import 'package:athar/features/prayer/domain/madhab.dart';
import 'package:athar/features/prayer/domain/prayer_location.dart';
import 'package:athar/features/prayer/domain/prayer_settings.dart';
import 'package:athar/features/prayer/domain/prayer_times.dart';
import 'package:flutter_test/flutter_test.dart';

PrayerSettings _full() => PrayerSettings(
  methodId: 'umm_al_qura',
  madhab: AsrMadhab.hanafi,
  highLatitudeRule: HighLatitudeRule.seventhOfTheNight,
  adjustments: PrayerAdjustments.none
      .withValue(Prayer.fajr, -3)
      .withValue(Prayer.isha, 30),
  location: PrayerLocation(
    latitude: 21.4225,
    longitude: 39.8262,
    timeZoneId: 'Asia/Riyadh',
    label: 'مكة',
  ),
);

/// مفاتيح صالحة كاملة، يعدّل كل اختبار واحدًا منها.
Map<String, String> _valid() => encodePrayerSettings(_full());

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  group('الترميز', () {
    test('الإعدادات الافتراضية لا تُنتج أي مفتاح', () {
      expect(encodePrayerSettings(const PrayerSettings()), isEmpty);
    });

    test('المفاتيح الثابتة لإعدادات كاملة', () {
      expect(_valid(), {
        'prayer.format': '1',
        'prayer.method': 'umm_al_qura',
        'prayer.madhab': 'hanafi',
        'prayer.high_latitude_rule': 'seventh_of_the_night',
        'prayer.adjust.fajr': '-3',
        'prayer.adjust.isha': '30',
        'prayer.location.latitude': '21.4225',
        'prayer.location.longitude': '39.8262',
        'prayer.location.time_zone': 'Asia/Riyadh',
        'prayer.location.label': 'مكة',
      });
    });

    test('كل المفاتيح تبدأ بـ prayer.', () {
      expect(_valid().keys, everyElement(startsWith(prayerKeyPrefix)));
    });

    test('القيم الافتراضية لا تُكتب: الجمهور، والتلقائي، والتعديل صفر', () {
      final keys = encodePrayerSettings(
        const PrayerSettings(methodId: 'egyptian'),
      );
      expect(keys, {'prayer.format': '1', 'prayer.method': 'egyptian'});
    });

    test('موقع بلا اسم لا يكتب مفتاح الاسم', () {
      final keys = encodePrayerSettings(
        PrayerSettings(
          location: PrayerLocation(
            latitude: 51.5,
            longitude: -0.12,
            timeZoneId: 'Europe/London',
          ),
        ),
      );
      expect(keys.containsKey(PrayerKeys.label), isFalse);
      expect(keys[PrayerKeys.longitude], '-0.1200');
    });

    test('الإحداثيات تُقرّب لأربع منازل عند الحفظ (خصوصية)', () {
      final keys = encodePrayerSettings(
        PrayerSettings(
          location: PrayerLocation(
            latitude: 21.42252418,
            longitude: -39.82618186,
            timeZoneId: 'Asia/Riyadh',
          ),
        ),
      );
      expect(keys[PrayerKeys.latitude], '21.4225');
      expect(keys[PrayerKeys.longitude], '-39.8262');
    });

    test('كل قواعد خطوط العرض لها مفتاح ثابت مختلف', () {
      final values = {
        for (final r in HighLatitudeRule.values)
          encodePrayerSettings(
            PrayerSettings(highLatitudeRule: r),
          )[PrayerKeys.highLatitudeRule],
      };
      expect(values, {
        'middle_of_the_night',
        'seventh_of_the_night',
        'twilight_angle',
      });
    });
  });

  group('الذهاب والعودة', () {
    test('إعدادات كاملة تعود كما هي دون مشكلات', () {
      final decoded = decodePrayerSettings(_valid());
      expect(decoded.settings, _full());
      expect(decoded.issues, isEmpty);
    });

    test('لا مفاتيح: إعدادات افتراضية دون مشكلات', () {
      final decoded = decodePrayerSettings(const {});
      expect(decoded.settings, const PrayerSettings());
      expect(decoded.issues, isEmpty);
    });

    test('كل طرق الحساب تعود', () {
      for (final m in CalculationMethod.values) {
        final s = PrayerSettings(methodId: m.id);
        expect(decodePrayerSettings(encodePrayerSettings(s)).settings, s);
      }
    });

    test('كل قواعد خطوط العرض والمذهبين تعود', () {
      for (final r in HighLatitudeRule.values) {
        for (final a in AsrMadhab.values) {
          final s = PrayerSettings(madhab: a, highLatitudeRule: r);
          expect(decodePrayerSettings(encodePrayerSettings(s)).settings, s);
        }
      }
    });

    test('التعديلات على الحدين ±30 لكل صلاة تعود', () {
      for (final p in Prayer.values) {
        for (final m in [-30, 30]) {
          final s = PrayerSettings(
            adjustments: PrayerAdjustments.none.withValue(p, m),
          );
          expect(decodePrayerSettings(encodePrayerSettings(s)).settings, s);
        }
      }
    });

    test('الحدود الجغرافية ±90 و±180 تعود', () {
      final s = PrayerSettings(
        location: PrayerLocation(
          latitude: -90,
          longitude: 180,
          timeZoneId: 'UTC',
        ),
      );
      expect(decodePrayerSettings(encodePrayerSettings(s)).settings, s);
    });

    test('مفاتيح غير الصلاة تُتجاهل', () {
      final raw = {..._valid(), 'tasbeeh.haptics': 'true', 'other': 'x'};
      final decoded = decodePrayerSettings(raw);
      expect(decoded.settings, _full());
      expect(decoded.issues, isEmpty);
    });

    test('مفتاح صلاة مجهول (من إصدار أحدث) يُتجاهل', () {
      final raw = {..._valid(), 'prayer.future_option': 'on'};
      expect(decodePrayerSettings(raw).settings, _full());
    });
  });

  group('القراءة المتسامحة', () {
    test('صيغة أحدث: يُستعاد المفهوم ويُبلَّغ', () {
      final decoded = decodePrayerSettings({
        ..._valid(),
        PrayerKeys.format: '2',
      });
      expect(decoded.settings, _full());
      expect(decoded.issues, {PrayerRestoreIssue.newerFormat});
    });

    test('رقم صيغة مفقود أو غير مقروء يُبلَّغ ولا يمنع البقية', () {
      for (final raw in [
        {..._valid()}..remove(PrayerKeys.format),
        {..._valid(), PrayerKeys.format: 'one'},
      ]) {
        final decoded = decodePrayerSettings(raw);
        expect(decoded.settings, _full());
        expect(decoded.issues, {PrayerRestoreIssue.invalidFormat});
      }
    });

    test('طريقة مجهولة تُسقط الطريقة وحدها', () {
      final decoded = decodePrayerSettings({
        ..._valid(),
        PrayerKeys.method: 'removed_method',
      });
      expect(decoded.settings.methodId, isNull);
      expect(decoded.settings.location, _full().location);
      expect(decoded.issues, {PrayerRestoreIssue.unknownMethod});
    });

    test('مذهب غير صالح يعود إلى الجمهور', () {
      final decoded = decodePrayerSettings({
        ..._valid(),
        PrayerKeys.madhab: 'HANAFI',
      });
      expect(decoded.settings.madhab, AsrMadhab.standard);
      expect(decoded.issues, {PrayerRestoreIssue.invalidMadhab});
    });

    test('قاعدة غير صالحة تعود إلى التلقائي', () {
      final decoded = decodePrayerSettings({
        ..._valid(),
        PrayerKeys.highLatitudeRule: 'angle',
      });
      expect(decoded.settings.highLatitudeRule, isNull);
      expect(decoded.issues, {PrayerRestoreIssue.invalidHighLatitudeRule});
    });

    test('تعديل غير عددي أو خارج ±30 يُسقط وحده', () {
      for (final bad in ['x', '31', '-31', '1.5', '']) {
        final decoded = decodePrayerSettings({
          ..._valid(),
          PrayerKeys.adjustment(Prayer.fajr): bad,
        });
        expect(decoded.settings.adjustments.of(Prayer.fajr), 0, reason: bad);
        expect(decoded.settings.adjustments.of(Prayer.isha), 30);
        expect(decoded.issues, {PrayerRestoreIssue.invalidAdjustment});
      }
    });

    test('الموقع كله أو لا شيء: حقل ناقص يُسقط الموقع', () {
      for (final key in [
        PrayerKeys.latitude,
        PrayerKeys.longitude,
        PrayerKeys.timeZone,
      ]) {
        final decoded = decodePrayerSettings({..._valid()}..remove(key));
        expect(decoded.settings.location, isNull, reason: key);
        expect(decoded.settings.methodId, 'umm_al_qura');
        expect(decoded.issues, {PrayerRestoreIssue.invalidLocation});
      }
    });

    test('اسم بلا إحداثيات يُبلَّغ موقعًا غير صالح', () {
      final decoded = decodePrayerSettings({
        PrayerKeys.format: '1',
        PrayerKeys.label: 'البيت',
      });
      expect(decoded.settings.location, isNull);
      expect(decoded.issues, {PrayerRestoreIssue.invalidLocation});
    });

    test('إحداثيات خارج الحدود أو غير منتهية تُسقط الموقع', () {
      for (final entry in {
        PrayerKeys.latitude: ['90.0001', '-91', 'NaN', 'Infinity', 'north'],
        PrayerKeys.longitude: ['180.5', '-181', 'NaN', ''],
      }.entries) {
        for (final bad in entry.value) {
          final decoded = decodePrayerSettings({..._valid(), entry.key: bad});
          expect(decoded.settings.location, isNull, reason: bad);
          expect(decoded.issues, {PrayerRestoreIssue.invalidLocation});
        }
      }
    });

    test('منطقة زمنية لم تعد معروفة تُسقط الموقع بسبب واضح', () {
      final decoded = decodePrayerSettings({
        ..._valid(),
        PrayerKeys.timeZone: 'Mars/Olympus_Mons',
      });
      expect(decoded.settings.location, isNull);
      expect(decoded.settings.methodId, 'umm_al_qura');
      expect(decoded.issues, {PrayerRestoreIssue.unknownTimeZone});
    });

    test('عدة مشكلات تُجمع معًا ولا يرمي الترميز استثناءً', () {
      final decoded = decodePrayerSettings({
        PrayerKeys.format: '?',
        PrayerKeys.method: '?',
        PrayerKeys.madhab: '?',
        PrayerKeys.highLatitudeRule: '?',
        PrayerKeys.adjustment(Prayer.asr): '?',
        PrayerKeys.latitude: '?',
      });
      expect(decoded.settings, const PrayerSettings());
      expect(decoded.issues, {
        PrayerRestoreIssue.invalidFormat,
        PrayerRestoreIssue.unknownMethod,
        PrayerRestoreIssue.invalidMadhab,
        PrayerRestoreIssue.invalidHighLatitudeRule,
        PrayerRestoreIssue.invalidAdjustment,
        PrayerRestoreIssue.invalidLocation,
      });
    });

    test('القيمة المقرّبة بعد الاستعادة تختلف عن المدخلة بأقل من 0.00005°', () {
      final input = PrayerLocation(
        latitude: 33.51384719,
        longitude: 36.27652901,
        timeZoneId: 'Asia/Damascus',
      );
      final restored = decodePrayerSettings(
        encodePrayerSettings(PrayerSettings(location: input)),
      ).settings.location!;
      expect((restored.latitude - input.latitude).abs(), lessThan(0.00005));
      expect((restored.longitude - input.longitude).abs(), lessThan(0.00005));
      expect(restored.timeZoneId, 'Asia/Damascus');
    });
  });
}
