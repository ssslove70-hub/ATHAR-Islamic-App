// حساب مواقيت الصلاة ليوم مدني في موقع. دوال خالصة: لا شبكة ولا تخزين
// ولا ساعة الجهاز. منقول من PrayerDay.ts في adhan-js (رخصة MIT،
// © 2016 Batoul Apps)، دون معالجة الدائرة القطبية: حيث لا تُحسب الأوقات
// يرجع الحساب null، ولا تُعرض أوقات تقريبية.

import 'calculation_method.dart';
import 'high_latitude_rule.dart';
import 'madhab.dart';
import 'prayer_times.dart';
import 'solar_position.dart';

/// أقل فاصل بين وقتين متتاليين. ما دونه يُعد الحساب غير صالح.
const _minimumGap = Duration(minutes: 5);

/// لجنة رؤية الهلال تستعمل سُبع الليل من خط العرض 55 فما فوق.
const _seasonalSeventhLatitude = 55.0;

class PrayerCalculator {
  /// [highLatitudeRule] إن تُرك فارغًا: سُبع الليل فوق خط العرض 48،
  /// ونصف الليل دونه، كما توصي adhan-js.
  PrayerCalculator({
    required this.latitude,
    required this.longitude,
    required this.method,
    this.madhab = AsrMadhab.standard,
    HighLatitudeRule? highLatitudeRule,
    this.adjustments = PrayerAdjustments.none,
    this.shafaq = Shafaq.general,
  }) : highLatitudeRule =
           highLatitudeRule ??
           (latitude.abs() > 48
               ? HighLatitudeRule.seventhOfTheNight
               : HighLatitudeRule.middleOfTheNight) {
    if (!latitude.isFinite || latitude.abs() > 90) {
      throw ArgumentError.value(latitude, 'latitude', 'must be within ±90');
    }
    if (!longitude.isFinite || longitude.abs() > 180) {
      throw ArgumentError.value(longitude, 'longitude', 'must be within ±180');
    }
  }

  final double latitude;
  final double longitude;
  final CalculationMethod method;
  final AsrMadhab madhab;
  final HighLatitudeRule highLatitudeRule;

  /// تعديلات المستخدم بالدقائق، تُضاف بعد تعديلات الطريقة والتقريب.
  final PrayerAdjustments adjustments;

  /// للعشاء في طريقة لجنة رؤية الهلال وحدها.
  final Shafaq shafaq;

  /// أوقات اليوم المدني ([date] تُقرأ منه السنة والشهر واليوم فقط)،
  /// أو null إن لم تُحسب الأوقات في هذا الموقع واليوم.
  PrayerTimes? timesFor(DateTime date) {
    final solar = SolarTime.forDate(
      date.year,
      date.month,
      date.day,
      latitude: latitude,
      longitude: longitude,
    );
    final day = _calculate(solar);
    return day == null ? null : _withUserAdjustments(day);
  }

  /// الوقت القادم بعد [instant]. [localDate] هو التاريخ المدني للحظة
  /// في منطقة الموقع. بعد العشاء يكون فجر الغد.
  ({Prayer prayer, DateTime time})? nextAfter(
    DateTime instant, {
    required DateTime localDate,
  }) {
    final today = timesFor(localDate);
    final next = today?.nextAt(instant);
    if (today != null && next != null) {
      return (prayer: next, time: today.timeOf(next));
    }
    final tomorrow = timesFor(_addDays(localDate, 1));
    if (tomorrow == null || !instant.isBefore(tomorrow.fajr)) return null;
    return (prayer: Prayer.fajr, time: tomorrow.fajr);
  }

  /// الوقت الحالي عند [instant]. قبل الفجر يكون عشاء الأمس.
  ({Prayer prayer, DateTime time})? currentAt(
    DateTime instant, {
    required DateTime localDate,
  }) {
    final today = timesFor(localDate);
    final current = today?.currentAt(instant);
    if (today != null && current != null) {
      return (prayer: current, time: today.timeOf(current));
    }
    final yesterday = timesFor(_addDays(localDate, -1));
    if (yesterday == null || instant.isBefore(yesterday.isha)) return null;
    return (prayer: Prayer.isha, time: yesterday.isha);
  }

  static DateTime _addDays(DateTime date, int days) =>
      DateTime.utc(date.year, date.month, date.day + days);

  _Day? _calculate(SolarTime solar) {
    final dhuhr = solar.utcDate(solar.transit);
    final sunrise = solar.utcDate(solar.sunrise);
    final sunset = solar.utcDate(solar.sunset);
    if (dhuhr == null || sunrise == null || sunset == null) return null;

    // الليل يحتاج شروق الغد.
    final tomorrow = solar.nextDay();
    final tomorrowSunrise = tomorrow.utcDate(tomorrow.sunrise);
    if (tomorrowSunrise == null) return null;
    final nightSeconds =
        tomorrowSunrise.difference(sunset).inMilliseconds / 1000;

    final asr = solar.utcDate(solar.afternoon(madhab.shadowLength));
    if (asr == null) return null;

    DateTime safeFajr;
    DateTime safeIsha;
    if (!method.seasonalTwilight) {
      final portions = highLatitudeRule.nightPortions(
        fajrAngle: method.fajrAngle,
        ishaAngle: method.ishaAngle,
      );
      safeFajr = _addSeconds(sunrise, -portions.fajr * nightSeconds);
      safeIsha = _addSeconds(sunset, portions.isha * nightSeconds);
    } else {
      final local = solar.localDate;
      safeFajr = Astronomical.seasonAdjustedMorningTwilight(
        latitude,
        local.dayOfYear,
        local.year,
        sunrise,
      );
      safeIsha = Astronomical.seasonAdjustedEveningTwilight(
        latitude,
        local.dayOfYear,
        local.year,
        sunset,
        shafaq,
      );
    }

    final useSeventh =
        method.seasonalTwilight && latitude.abs() >= _seasonalSeventhLatitude;

    var fajr = useSeventh
        ? _addSeconds(sunrise, -nightSeconds / 7)
        : solar.utcDate(
            solar.hourAngle(-method.fajrAngle, afterTransit: false),
          );
    if (fajr == null ||
        !_hasMinimumGap(fajr, sunrise) ||
        safeFajr.isAfter(fajr)) {
      fajr = safeFajr;
    }

    DateTime? isha;
    if (method.ishaInterval > 0) {
      isha = sunset.add(Duration(minutes: method.ishaInterval));
    } else {
      isha = useSeventh
          ? _addSeconds(sunset, nightSeconds / 7)
          : solar.utcDate(
              solar.hourAngle(-method.ishaAngle, afterTransit: true),
            );
      if (isha == null ||
          !_hasMinimumGap(sunset, isha) ||
          safeIsha.isBefore(isha)) {
        isha = safeIsha;
      }
    }

    var maghrib = sunset;
    if (method.maghribAngle != 0) {
      final angleBased = solar.utcDate(
        solar.hourAngle(-method.maghribAngle, afterTransit: true),
      );
      if (angleBased != null &&
          sunset.isBefore(angleBased) &&
          isha.isAfter(angleBased)) {
        maghrib = angleBased;
      }
    }

    final offsets = method.adjustments;
    DateTime adjusted(DateTime time, int minutes) =>
        _roundedMinute(time.add(Duration(minutes: minutes)), method.rounding);

    return _validated(
      _Day(
        fajr: adjusted(fajr, offsets.fajr),
        sunrise: adjusted(sunrise, offsets.sunrise),
        dhuhr: adjusted(dhuhr, offsets.dhuhr),
        asr: adjusted(asr, offsets.asr),
        maghrib: adjusted(maghrib, offsets.maghrib),
        isha: adjusted(isha, offsets.isha),
      ),
    );
  }

  PrayerTimes? _withUserAdjustments(_Day day) {
    final a = adjustments;
    final result = _validated(
      _Day(
        fajr: day.fajr.add(Duration(minutes: a.fajr)),
        sunrise: day.sunrise.add(Duration(minutes: a.sunrise)),
        dhuhr: day.dhuhr.add(Duration(minutes: a.dhuhr)),
        asr: day.asr.add(Duration(minutes: a.asr)),
        maghrib: day.maghrib.add(Duration(minutes: a.maghrib)),
        isha: day.isha.add(Duration(minutes: a.isha)),
      ),
    );
    if (result == null) return null;
    return PrayerTimes(
      fajr: result.fajr,
      sunrise: result.sunrise,
      dhuhr: result.dhuhr,
      asr: result.asr,
      maghrib: result.maghrib,
      isha: result.isha,
    );
  }

  static DateTime _addSeconds(DateTime time, double seconds) =>
      time.add(Duration(microseconds: (seconds * 1e6).round()));

  static bool _hasMinimumGap(DateTime a, DateTime b) =>
      b.difference(a) >= _minimumGap;

  static _Day? _validated(_Day day) {
    final ordered =
        _hasMinimumGap(day.fajr, day.sunrise) &&
        _hasMinimumGap(day.sunrise, day.dhuhr) &&
        _hasMinimumGap(day.dhuhr, day.asr) &&
        _hasMinimumGap(day.asr, day.maghrib) &&
        _hasMinimumGap(day.maghrib, day.isha);
    return ordered ? day : null;
  }

  /// يحذف كسور الثانية ثم يقرّب إلى دقيقة.
  static DateTime _roundedMinute(DateTime time, PrayerRounding rounding) {
    final seconds = (time.millisecondsSinceEpoch / 1000).floor();
    final minutes = switch (rounding) {
      PrayerRounding.nearest => (seconds / 60).round(),
      PrayerRounding.up => (seconds / 60).ceil(),
    };
    return DateTime.fromMillisecondsSinceEpoch(minutes * 60000, isUtc: true);
  }
}

class _Day {
  const _Day({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
}
