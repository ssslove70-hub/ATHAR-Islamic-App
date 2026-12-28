import 'package:flutter/foundation.dart';

import 'calculation_method.dart';
import 'high_latitude_rule.dart';
import 'madhab.dart';
import 'prayer_location.dart';
import 'prayer_times.dart';

/// ما ينقص قبل عرض الأوقات.
enum PrayerSetupMissing { method, location }

/// إعدادات المواقيت. لا طريقة ولا موقع افتراضيان: لا تُعرض أوقات قبل
/// اختيارهما. الحفظ الدائم في مرحلة لاحقة؛ الآن في الذاكرة فقط.
@immutable
class PrayerSettings {
  const PrayerSettings({
    this.methodId,
    this.madhab = AsrMadhab.standard,
    this.highLatitudeRule,
    this.adjustments = PrayerAdjustments.none,
    this.location,
  });

  final String? methodId;
  final AsrMadhab madhab;

  /// null: القاعدة التلقائية الموصى بها حسب خط العرض.
  final HighLatitudeRule? highLatitudeRule;
  final PrayerAdjustments adjustments;
  final PrayerLocation? location;

  /// أقصى تعديل بالدقائق لكل وقت.
  static const maxAdjustmentMinutes = 30;

  CalculationMethod? get method =>
      methodId == null ? null : CalculationMethod.byId(methodId!);

  Set<PrayerSetupMissing> get missing => {
    if (method == null) PrayerSetupMissing.method,
    if (location == null) PrayerSetupMissing.location,
  };

  bool get isConfigured => missing.isEmpty;

  PrayerSettings copyWith({
    String? methodId,
    AsrMadhab? madhab,
    HighLatitudeRule? Function()? highLatitudeRule,
    PrayerAdjustments? adjustments,
    PrayerLocation? Function()? location,
  }) => PrayerSettings(
    methodId: methodId ?? this.methodId,
    madhab: madhab ?? this.madhab,
    highLatitudeRule: highLatitudeRule == null
        ? this.highLatitudeRule
        : highLatitudeRule(),
    adjustments: adjustments ?? this.adjustments,
    location: location == null ? this.location : location(),
  );

  @override
  bool operator ==(Object other) =>
      other is PrayerSettings &&
      other.methodId == methodId &&
      other.madhab == madhab &&
      other.highLatitudeRule == highLatitudeRule &&
      other.adjustments == adjustments &&
      other.location == location;

  @override
  int get hashCode =>
      Object.hash(methodId, madhab, highLatitudeRule, adjustments, location);
}

extension PrayerAdjustmentsEdit on PrayerAdjustments {
  int of(Prayer prayer) => switch (prayer) {
    Prayer.fajr => fajr,
    Prayer.sunrise => sunrise,
    Prayer.dhuhr => dhuhr,
    Prayer.asr => asr,
    Prayer.maghrib => maghrib,
    Prayer.isha => isha,
  };

  PrayerAdjustments withValue(Prayer prayer, int minutes) => PrayerAdjustments(
    fajr: prayer == Prayer.fajr ? minutes : fajr,
    sunrise: prayer == Prayer.sunrise ? minutes : sunrise,
    dhuhr: prayer == Prayer.dhuhr ? minutes : dhuhr,
    asr: prayer == Prayer.asr ? minutes : asr,
    maghrib: prayer == Prayer.maghrib ? minutes : maghrib,
    isha: prayer == Prayer.isha ? minutes : isha,
  );
}
