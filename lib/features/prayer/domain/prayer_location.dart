import '../../clock/data/time_zone_service.dart';

/// موقع حساب المواقيت كما أدخله المستخدم يدويًا. لا GPS ولا قيمة مخمّنة.
/// المنطقة الزمنية خاصة بالموقع، مستقلة عن منطقة الساعة في الإعدادات.
class PrayerLocation {
  PrayerLocation({
    required this.latitude,
    required this.longitude,
    required this.timeZoneId,
    String? label,
  }) : label = (label == null || label.trim().isEmpty) ? null : label.trim() {
    if (!latitude.isFinite || latitude.abs() > 90) {
      throw ArgumentError.value(latitude, 'latitude', 'must be within ±90');
    }
    if (!longitude.isFinite || longitude.abs() > 180) {
      throw ArgumentError.value(longitude, 'longitude', 'must be within ±180');
    }
    if (!TimeZoneService.isValid(timeZoneId)) {
      throw ArgumentError.value(timeZoneId, 'timeZoneId', 'unknown time zone');
    }
  }

  final double latitude;
  final double longitude;
  final String timeZoneId;

  /// اسم اختياري يكتبه المستخدم، مثل «البيت».
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is PrayerLocation &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.timeZoneId == timeZoneId &&
      other.label == label;

  @override
  int get hashCode => Object.hash(latitude, longitude, timeZoneId, label);
}
