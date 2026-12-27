/// الأوقات الست بترتيبها في اليوم.
enum Prayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

/// أوقات يوم واحد، كلها لحظات بتوقيت UTC.
/// التحويل إلى الوقت المحلي في طبقة العرض عبر `TimeZoneService.inZone`.
class PrayerTimes {
  PrayerTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  }) : assert(
         fajr.isUtc &&
             sunrise.isUtc &&
             dhuhr.isUtc &&
             asr.isUtc &&
             maghrib.isUtc &&
             isha.isUtc,
         'prayer times must be UTC instants',
       );

  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  DateTime timeOf(Prayer prayer) => switch (prayer) {
    Prayer.fajr => fajr,
    Prayer.sunrise => sunrise,
    Prayer.dhuhr => dhuhr,
    Prayer.asr => asr,
    Prayer.maghrib => maghrib,
    Prayer.isha => isha,
  };

  /// آخر وقت دخل عند [instant]، أو null قبل فجر هذا اليوم.
  Prayer? currentAt(DateTime instant) {
    for (final prayer in Prayer.values.reversed) {
      if (!instant.isBefore(timeOf(prayer))) return prayer;
    }
    return null;
  }

  /// أول وقت لم يدخل بعد عند [instant]، أو null بعد عشاء هذا اليوم.
  Prayer? nextAt(DateTime instant) {
    for (final prayer in Prayer.values) {
      if (instant.isBefore(timeOf(prayer))) return prayer;
    }
    return null;
  }

  @override
  String toString() =>
      'PrayerTimes(fajr: $fajr, sunrise: $sunrise, '
      'dhuhr: $dhuhr, asr: $asr, maghrib: $maghrib, isha: $isha)';
}
