import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/qibla/domain/qibla_calculator.dart';
import 'package:athar/features/qibla/presentation/qibla_providers.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(TimeZoneService.ensureInitialized);

  ProviderContainer container() {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    return c;
  }

  void place(ProviderContainer c, double lat, double lon, String zone) => c
      .read(settingsProvider.notifier)
      .setPrayerLocation(latitude: lat, longitude: lon, timeZoneId: zone);

  test('بلا موقع صلاة: QiblaNoLocation', () {
    expect(container().read(qiblaViewProvider), isA<QiblaNoLocation>());
  });

  test('بموقع: QiblaReady بزاوية المحرك ومسافته', () {
    final c = container();
    place(c, 51.5074, -0.1278, 'Europe/London');
    final v = c.read(qiblaViewProvider) as QiblaReady;
    expect(v.geometry.bearing, qiblaBearing(51.5074, -0.1278));
    expect(v.geometry.distanceKm, distanceToKaabaKm(51.5074, -0.1278));
    expect(v.isDirectionSensitive, isFalse);
    expect(v.location.timeZoneId, 'Europe/London');
  });

  test('أقل من 1 كم من الكعبة: QiblaAtKaaba', () {
    final c = container();
    place(c, 21.4225, 39.8262, 'Asia/Riyadh');
    expect(c.read(qiblaViewProvider), isA<QiblaAtKaaba>());
  });

  test('النقطة المقابلة للكعبة: QiblaNearAntipode', () {
    final c = container();
    place(c, -21.4225, -140.1738, 'Pacific/Tahiti');
    expect(c.read(qiblaViewProvider), isA<QiblaNearAntipode>());
  });

  test('أبعد من 19,000 كم دون النقطة المقابلة: جاهز مع تنبيه الحساسية', () {
    final c = container();
    place(c, -21.4225, -132.1738, 'Pacific/Pitcairn');
    final v = c.read(qiblaViewProvider) as QiblaReady;
    expect(v.isDirectionSensitive, isTrue);
  });

  test('تغيير الموقع ومسحه يحدّثان الحالة، وإعدادات أخرى لا تؤثر', () {
    final c = container();
    QiblaView view() => c.read(qiblaViewProvider);
    expect(view(), isA<QiblaNoLocation>());
    place(c, 51.5074, -0.1278, 'Europe/London');
    final london = view() as QiblaReady;
    c.read(settingsProvider.notifier).setPrayerMethod('egyptian');
    c.read(settingsProvider.notifier).setTimeZone('Asia/Tokyo');
    expect(identical(view(), london), isTrue, reason: 'unrelated settings');
    place(c, -6.2088, 106.8456, 'Asia/Jakarta');
    expect(
      (view() as QiblaReady).geometry.bearing,
      qiblaBearing(-6.2088, 106.8456),
    );
    c.read(settingsProvider.notifier).clearPrayerLocation();
    expect(view(), isA<QiblaNoLocation>());
  });
}
