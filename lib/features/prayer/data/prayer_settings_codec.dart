import 'package:flutter/foundation.dart';

import '../domain/calculation_method.dart';
import '../domain/high_latitude_rule.dart';
import '../domain/madhab.dart';
import '../domain/prayer_location.dart';
import '../domain/prayer_settings.dart';
import '../domain/prayer_times.dart';

/// صيغة حفظ إعدادات الصلاة في جدول `user_settings` (مفتاح/قيمة).
///
/// المفاتيح ثابتة لا تتبع أسماء الرموز في الكود، فإعادة تسمية enum
/// لا تُفسد بيانات محفوظة. أي تغيير غير متوافق يرفع [prayerSettingsFormat].
const prayerSettingsFormat = 1;

/// بادئة كل مفاتيح الصلاة. لا يُكتب ولا يُحذف غيرها.
const prayerKeyPrefix = 'prayer.';

/// منازل الإحداثيات العشرية عند الحفظ (نحو 11 مترًا)، كما يشترط
/// docs/PRIVACY.md «دقة مخفّضة عند الحفظ».
const savedCoordinateDecimals = 4;

abstract final class PrayerKeys {
  static const format = 'prayer.format';
  static const method = 'prayer.method';
  static const madhab = 'prayer.madhab';
  static const highLatitudeRule = 'prayer.high_latitude_rule';
  static const latitude = 'prayer.location.latitude';
  static const longitude = 'prayer.location.longitude';
  static const timeZone = 'prayer.location.time_zone';
  static const label = 'prayer.location.label';

  static String adjustment(Prayer p) => 'prayer.adjust.${p.name}';
}

const _madhabKeys = {
  AsrMadhab.standard: 'standard',
  AsrMadhab.hanafi: 'hanafi',
};

const _ruleKeys = {
  HighLatitudeRule.middleOfTheNight: 'middle_of_the_night',
  HighLatitudeRule.seventhOfTheNight: 'seventh_of_the_night',
  HighLatitudeRule.twilightAngle: 'twilight_angle',
};

/// ما تعذّرت استعادته من البيانات المحفوظة. كل مشكلة تُسقط حقلها وحده.
enum PrayerRestoreIssue {
  /// صيغة أحدث من هذا الإصدار (بعد الرجوع إلى إصدار أقدم): يُستعاد المفهوم فقط.
  newerFormat,

  /// رقم الصيغة مفقود أو غير مقروء.
  invalidFormat,
  unknownMethod,
  invalidMadhab,
  invalidHighLatitudeRule,
  invalidAdjustment,

  /// الإحداثيات ناقصة أو خارج الحدود: يُسقط الموقع كله.
  invalidLocation,

  /// المنطقة الزمنية لم تعد في قاعدة المناطق: يُسقط الموقع كله.
  unknownTimeZone,
}

@immutable
class DecodedPrayerSettings {
  const DecodedPrayerSettings(this.settings, [this.issues = const {}]);

  final PrayerSettings settings;
  final Set<PrayerRestoreIssue> issues;
}

/// يحوّل الإعدادات إلى مفاتيح. الإعدادات الافتراضية لا تُنتج أي مفتاح،
/// فإعادة الضبط تعني حذف كل مفاتيح الصلاة.
Map<String, String> encodePrayerSettings(PrayerSettings s) {
  if (s == const PrayerSettings()) return const {};
  final location = s.location;
  return {
    PrayerKeys.format: '$prayerSettingsFormat',
    if (s.methodId != null) PrayerKeys.method: s.methodId!,
    if (s.madhab != AsrMadhab.standard)
      PrayerKeys.madhab: _madhabKeys[s.madhab]!,
    if (s.highLatitudeRule != null)
      PrayerKeys.highLatitudeRule: _ruleKeys[s.highLatitudeRule]!,
    for (final p in Prayer.values)
      if (s.adjustments.of(p) != 0)
        PrayerKeys.adjustment(p): '${s.adjustments.of(p)}',
    if (location != null) ...{
      PrayerKeys.latitude: location.latitude.toStringAsFixed(
        savedCoordinateDecimals,
      ),
      PrayerKeys.longitude: location.longitude.toStringAsFixed(
        savedCoordinateDecimals,
      ),
      PrayerKeys.timeZone: location.timeZoneId,
      if (location.label != null) PrayerKeys.label: location.label!,
    },
  };
}

/// يقرأ المفاتيح بتسامح: المجهول يُتجاهل، وغير الصالح يُسقط حقله وحده
/// ويُسجَّل في [DecodedPrayerSettings.issues]. لا يرمي استثناءً.
DecodedPrayerSettings decodePrayerSettings(Map<String, String> raw) {
  final values = {
    for (final e in raw.entries)
      if (e.key.startsWith(prayerKeyPrefix)) e.key: e.value,
  };
  if (values.isEmpty) return const DecodedPrayerSettings(PrayerSettings());

  final issues = <PrayerRestoreIssue>{};
  final format = int.tryParse(values[PrayerKeys.format] ?? '');
  if (format == null) {
    issues.add(PrayerRestoreIssue.invalidFormat);
  } else if (format > prayerSettingsFormat) {
    issues.add(PrayerRestoreIssue.newerFormat);
  }

  String? methodId = values[PrayerKeys.method];
  if (methodId != null && CalculationMethod.byId(methodId) == null) {
    issues.add(PrayerRestoreIssue.unknownMethod);
    methodId = null;
  }

  var madhab = AsrMadhab.standard;
  final madhabValue = values[PrayerKeys.madhab];
  if (madhabValue != null) {
    final found = _keyOf(_madhabKeys, madhabValue);
    if (found == null) {
      issues.add(PrayerRestoreIssue.invalidMadhab);
    } else {
      madhab = found;
    }
  }

  HighLatitudeRule? rule;
  final ruleValue = values[PrayerKeys.highLatitudeRule];
  if (ruleValue != null) {
    rule = _keyOf(_ruleKeys, ruleValue);
    if (rule == null) issues.add(PrayerRestoreIssue.invalidHighLatitudeRule);
  }

  var adjustments = PrayerAdjustments.none;
  for (final p in Prayer.values) {
    final text = values[PrayerKeys.adjustment(p)];
    if (text == null) continue;
    final minutes = int.tryParse(text);
    if (minutes == null ||
        minutes.abs() > PrayerSettings.maxAdjustmentMinutes) {
      issues.add(PrayerRestoreIssue.invalidAdjustment);
      continue;
    }
    adjustments = adjustments.withValue(p, minutes);
  }

  final location = _decodeLocation(values, issues);

  return DecodedPrayerSettings(
    PrayerSettings(
      methodId: methodId,
      madhab: madhab,
      highLatitudeRule: rule,
      adjustments: adjustments,
      location: location,
    ),
    Set.unmodifiable(issues),
  );
}

PrayerLocation? _decodeLocation(
  Map<String, String> values,
  Set<PrayerRestoreIssue> issues,
) {
  const keys = [
    PrayerKeys.latitude,
    PrayerKeys.longitude,
    PrayerKeys.timeZone,
    PrayerKeys.label,
  ];
  if (!keys.any(values.containsKey)) return null;
  final lat = double.tryParse(values[PrayerKeys.latitude] ?? '');
  final lon = double.tryParse(values[PrayerKeys.longitude] ?? '');
  final zone = values[PrayerKeys.timeZone];
  if (lat == null ||
      lon == null ||
      !lat.isFinite ||
      !lon.isFinite ||
      lat.abs() > 90 ||
      lon.abs() > 180 ||
      zone == null) {
    issues.add(PrayerRestoreIssue.invalidLocation);
    return null;
  }
  try {
    return PrayerLocation(
      latitude: lat,
      longitude: lon,
      timeZoneId: zone,
      label: values[PrayerKeys.label],
    );
  } on ArgumentError {
    // الإحداثيات تحققت أعلاه، فالسبب المنطقة الزمنية.
    issues.add(PrayerRestoreIssue.unknownTimeZone);
    return null;
  }
}

T? _keyOf<T>(Map<T, String> map, String value) {
  for (final e in map.entries) {
    if (e.value == value) return e.key;
  }
  return null;
}
