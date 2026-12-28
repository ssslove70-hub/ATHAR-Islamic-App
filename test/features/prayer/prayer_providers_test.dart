import 'package:athar/features/clock/data/time_zone_service.dart';
import 'package:athar/features/clock/presentation/clock_providers.dart';
import 'package:athar/features/prayer/domain/prayer_times.dart';
import 'package:athar/features/prayer/presentation/prayer_providers.dart';
import 'package:athar/features/settings/presentation/settings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

/// حاوية بساعة ثابتة عند [now].
Future<ProviderContainer> _at(
  DateTime now, {
  String? method = 'umm_al_qura',
  double lat = 21.427009,
  double lon = 39.828685,
  String zone = 'Asia/Riyadh',
  bool location = true,
}) async {
  final c = ProviderContainer(
    overrides: [clockTickProvider.overrideWith((ref) => Stream.value(now))],
  );
  addTearDown(c.dispose);
  final ctrl = c.read(settingsProvider.notifier);
  if (method != null) ctrl.setPrayerMethod(method);
  if (location) {
    ctrl.setPrayerLocation(latitude: lat, longitude: lon, timeZoneId: zone);
  }
  c.listen(prayerViewProvider, (_, _) {});
  await c.read(clockTickProvider.future);
  return c;
}

PrayerView _view(ProviderContainer c) =>
    c.read(prayerViewProvider).requireValue;

DateTime _riyadh(int y, int m, int d, int h, int min) =>
    DateTime.fromMillisecondsSinceEpoch(
      tz.TZDateTime(
        tz.getLocation('Asia/Riyadh'),
        y,
        m,
        d,
        h,
        min,
      ).millisecondsSinceEpoch,
      isUtc: true,
    );

void main() {
  TimeZoneService.ensureInitialized();

  test('لا أوقات حتى تكتمل الطريقة والموقع', () async {
    final now = DateTime.utc(2016, 1, 5, 9);
    final none = await _at(now, method: null, location: false);
    expect((_view(none) as PrayerNotConfigured).missing.length, 2);
    final methodOnly = await _at(now, location: false);
    expect(_view(methodOnly), isA<PrayerNotConfigured>());
    final locationOnly = await _at(now, method: null);
    expect(_view(locationOnly), isA<PrayerNotConfigured>());
  });

  group('مكة 2016-01-05 (أم القرى): الحالي والقادم والمتبقي', () {
    test('بعد منتصف الليل: لا حالي من اليوم، والقادم فجر اليوم 5:38', () async {
      final now = _riyadh(2016, 1, 5, 0, 30);
      final v = _view(await _at(now)) as PrayerReady;
      expect(v.localDate, DateTime.utc(2016, 1, 5));
      expect(v.currentToday, isNull);
      expect(v.next!.prayer, Prayer.fajr);
      expect(v.next!.time, _riyadh(2016, 1, 5, 5, 38));
      expect(v.remaining, const Duration(hours: 5, minutes: 8));
    });

    test('بين الأوقات: الحالي الظهر، والقادم العصر 3:31', () async {
      final now = _riyadh(2016, 1, 5, 13, 0);
      final v = _view(await _at(now)) as PrayerReady;
      expect(v.currentToday, Prayer.dhuhr);
      expect(v.next!.prayer, Prayer.asr);
      expect(v.next!.time, _riyadh(2016, 1, 5, 15, 31));
      expect(v.remaining, const Duration(hours: 2, minutes: 31));
    });

    test('عند لحظة دخول المغرب تمامًا يصير هو الحالي', () async {
      final now = _riyadh(2016, 1, 5, 17, 52);
      final v = _view(await _at(now)) as PrayerReady;
      expect(v.currentToday, Prayer.maghrib);
      expect(v.next!.prayer, Prayer.isha);
    });

    test('بعد العشاء: القادم فجر الغد', () async {
      final now = _riyadh(2016, 1, 5, 23, 0);
      final c = await _at(now);
      final v = _view(c) as PrayerReady;
      expect(v.currentToday, Prayer.isha);
      expect(v.next!.prayer, Prayer.fajr);
      final tomorrow = v.calculator.timesFor(DateTime.utc(2016, 1, 6))!;
      expect(v.next!.time, tomorrow.fajr);
      expect(v.remaining, tomorrow.fajr.difference(now));
    });

    test('الأوقات المعروضة هي حساب المحرك نفسه لذلك اليوم', () async {
      final v = _view(await _at(_riyadh(2016, 1, 5, 9, 0))) as PrayerReady;
      final expected = v.calculator.timesFor(DateTime.utc(2016, 1, 5))!;
      for (final p in Prayer.values) {
        expect(v.today.timeOf(p), expected.timeOf(p), reason: '$p');
      }
    });
  });

  test('اليوم المحلي من منطقة الموقع، لا من منطقة الساعة', () async {
    // 22:00 UTC يوم 5 = 01:00 في الرياض يوم 6، و17:00 في نيويورك يوم 5.
    final c = await _at(DateTime.utc(2016, 1, 5, 22));
    c.read(settingsProvider.notifier).setTimeZone('America/New_York');
    final v = _view(c) as PrayerReady;
    expect(v.localDate, DateTime.utc(2016, 1, 6));
  });

  test(
    'تغيّر اليوم مع النبضة: بعد منتصف الليل المحلي تتبدل أوقات اليوم',
    () async {
      final before =
          _view(await _at(_riyadh(2016, 1, 5, 23, 59))) as PrayerReady;
      final after = _view(await _at(_riyadh(2016, 1, 6, 0, 1))) as PrayerReady;
      expect(before.localDate, DateTime.utc(2016, 1, 5));
      expect(after.localDate, DateTime.utc(2016, 1, 6));
      expect(
        after.today.fajr,
        before.next!.time,
        reason: 'the next Fajr before midnight is today\'s Fajr after it',
      );
    },
  );

  test(
    'يوما تغيير التوقيت في Asia/Gaza: اليوم المحلي والمتبقي صحيحان',
    () async {
      final gaza = tz.getLocation('Asia/Gaza');
      var found = 0;
      for (var d = 1; d < 366; d++) {
        final day = DateTime.utc(2026, 1, d);
        final next = DateTime.utc(2026, 1, d + 1);
        if (tz.TZDateTime.from(
              day.add(const Duration(hours: 12)),
              gaza,
            ).timeZoneOffset ==
            tz.TZDateTime.from(
              next.add(const Duration(hours: 12)),
              gaza,
            ).timeZoneOffset) {
          continue;
        }
        found++;
        // ظهر اليوم التالي للتغيير بالتوقيت المحلي.
        final noon = tz.TZDateTime(
          gaza,
          next.year,
          next.month,
          next.day,
          12,
        ).toUtc();
        final v = _view(
          await _at(
            noon,
            method: 'egyptian',
            lat: 31.5017,
            lon: 34.4668,
            zone: 'Asia/Gaza',
          ),
        ) as PrayerReady;
        expect(v.localDate, next);
        expect(v.today.dhuhr, v.calculator.timesFor(next)!.dhuhr);
        expect(v.remaining, v.next!.time.difference(noon));
        final localDhuhr = TimeZoneService.inZone(v.today.dhuhr, 'Asia/Gaza');
        expect(
          localDhuhr.hour,
          anyOf(11, 12),
          reason: 'Gaza Dhuhr is near noon',
        );
      }
      expect(found, 2);
    },
  );

  test('داخل الدائرة القطبية صيفًا: غير متاح، لا أوقات', () async {
    final v = _view(
      await _at(
        DateTime.utc(2026, 6, 21, 10),
        method: 'muslim_world_league',
        lat: 69.6492,
        lon: 18.9553,
        zone: 'Europe/Oslo',
      ),
    );
    expect(v, isA<PrayerUnavailable>());
  });
}
