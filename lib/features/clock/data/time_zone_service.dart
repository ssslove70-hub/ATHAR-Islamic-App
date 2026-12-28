import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// المنطقة الزمنية الافتراضية للتطبيق.
const defaultTimeZoneId = 'Asia/Gaza';

/// قائمة مختارة من المناطق الزمنية المعروضة في الإعدادات.
/// يمكن توسيعها لاحقًا إلى القائمة الكاملة مع بحث.
const curatedTimeZoneIds = <String>[
  'Asia/Gaza',
  'Asia/Riyadh',
  'Asia/Amman',
  'Asia/Damascus',
  'Asia/Baghdad',
  'Africa/Cairo',
  'Asia/Dubai',
  'Asia/Qatar',
  'Asia/Kuwait',
  'Europe/Istanbul',
  'Africa/Casablanca',
  'Africa/Algiers',
  'Africa/Tunis',
  'Asia/Karachi',
  'Asia/Dhaka',
  'Asia/Jakarta',
  'Asia/Kuala_Lumpur',
  'Europe/London',
  'Europe/Paris',
  'America/New_York',
  'UTC',
];

/// خدمة المناطق الزمنية — تعمل دون إنترنت ببيانات IANA المضمّنة في حزمة `timezone`.
class TimeZoneService {
  TimeZoneService._();

  static bool _initialized = false;

  /// يُستدعى مرة واحدة عند بدء التطبيق (وفي الاختبارات).
  static void ensureInitialized() {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    _initialized = true;
  }

  static bool isValid(String id) {
    ensureInitialized();
    try {
      tz.getLocation(id);
      return true;
    } on tz.LocationNotFoundException {
      return false;
    }
  }

  /// كل معرّفات IANA في البيانات المضمّنة، مرتبة أبجديًا.
  static List<String> allIds() {
    ensureInitialized();
    return tz.timeZoneDatabase.locations.keys.toList()..sort();
  }

  /// يحوّل لحظة زمنية إلى الوقت المحلي في المنطقة [zoneId].
  static tz.TZDateTime inZone(DateTime instant, String zoneId) {
    ensureInitialized();
    return tz.TZDateTime.from(instant, tz.getLocation(zoneId));
  }
}
