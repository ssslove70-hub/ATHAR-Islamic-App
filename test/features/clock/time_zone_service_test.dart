import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  test('المنطقة الافتراضية Asia/Gaza', () {
    expect(defaultTimeZoneId, 'Asia/Gaza');
    expect(TimeZoneService.isValid(defaultTimeZoneId), isTrue);
  });

  test('كل المناطق في القائمة المختارة صالحة', () {
    for (final id in curatedTimeZoneIds) {
      expect(TimeZoneService.isValid(id), isTrue, reason: id);
    }
  });

  test('يرفض منطقة غير موجودة', () {
    expect(TimeZoneService.isValid('Mars/Olympus'), isFalse);
  });

  test('يحوّل اللحظة نفسها إلى وقت محلي صحيح', () {
    final instant = DateTime.utc(2024, 1, 15, 12);
    // الرياض UTC+3 دون توقيت صيفي.
    final riyadh = TimeZoneService.inZone(instant, 'Asia/Riyadh');
    expect(riyadh.hour, 15);
    // غزة في الشتاء UTC+2.
    final gaza = TimeZoneService.inZone(instant, 'Asia/Gaza');
    expect(gaza.hour, 14);
    expect(gaza.isAtSameMomentAs(instant), isTrue);
  });

  test('يتغير اليوم المحلي حسب المنطقة', () {
    final instant = DateTime.utc(2024, 1, 15, 23, 30);
    expect(TimeZoneService.inZone(instant, 'UTC').day, 15);
    expect(TimeZoneService.inZone(instant, 'Asia/Riyadh').day, 16);
  });
}
