import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../clock/data/time_zone_service.dart';
import '../../clock/presentation/clock_providers.dart';
import '../../settings/presentation/settings_controller.dart';
import '../domain/calculation_method.dart';
import '../domain/prayer_calculator.dart';
import '../domain/prayer_location.dart';
import '../domain/prayer_settings.dart';
import '../domain/prayer_times.dart';

/// ما تعرضه شاشة الصلاة وبطاقتها.
sealed class PrayerView {
  const PrayerView();
}

/// لم يُختر بعد ما يلزم: لا أوقات.
class PrayerNotConfigured extends PrayerView {
  const PrayerNotConfigured(this.missing);

  final Set<PrayerSetupMissing> missing;
}

/// الإعدادات كاملة، لكن الحساب لا يعطي أوقاتًا لهذا اليوم (مثل الدائرة
/// القطبية، أو تعديل يخل بالترتيب). لا تُعرض أوقات تقريبية.
class PrayerUnavailable extends PrayerView {
  const PrayerUnavailable({
    required this.settings,
    required this.method,
    required this.location,
    required this.localDate,
  });

  final PrayerSettings settings;
  final CalculationMethod method;
  final PrayerLocation location;
  final DateTime localDate;
}

class PrayerReady extends PrayerView {
  const PrayerReady({
    required this.settings,
    required this.method,
    required this.location,
    required this.calculator,
    required this.localDate,
    required this.today,
    required this.currentToday,
    required this.next,
    required this.remaining,
  });

  final PrayerSettings settings;
  final CalculationMethod method;
  final PrayerLocation location;
  final PrayerCalculator calculator;

  /// التاريخ المدني في منطقة الموقع (UTC، يُقرأ منه اليوم فقط).
  final DateTime localDate;
  final PrayerTimes today;

  /// الوقت الحالي من أوقات اليوم، أو null قبل فجره.
  final Prayer? currentToday;

  /// القادم، وقد يكون فجر الغد. null إن لم تُحسب أوقات الغد.
  final ({Prayer prayer, DateTime time})? next;
  final Duration? remaining;
}

/// الحاسبة من إعدادات الصلاة، أو null قبل اكتمالها.
final prayerCalculatorProvider = Provider<PrayerCalculator?>((ref) {
  final prayer = ref.watch(settingsProvider.select((s) => s.prayer));
  final method = prayer.method;
  final location = prayer.location;
  if (method == null || location == null) return null;
  return PrayerCalculator(
    latitude: location.latitude,
    longitude: location.longitude,
    method: method,
    madhab: prayer.madhab,
    highLatitudeRule: prayer.highLatitudeRule,
    adjustments: prayer.adjustments,
  );
});

/// أوقات يوم مدني، محفوظة مؤقتًا حتى تتغير الإعدادات، فلا يُعاد الحساب
/// الفلكي مع كل نبضة.
final prayerTimesForDateProvider = Provider.family<PrayerTimes?, DateTime>((
  ref,
  date,
) {
  return ref.watch(prayerCalculatorProvider)?.timesFor(date);
});

DateTime _civil(DateTime t) => DateTime.utc(t.year, t.month, t.day);

DateTime _addDays(DateTime date, int days) =>
    DateTime.utc(date.year, date.month, date.day + days);

final prayerViewProvider = Provider<AsyncValue<PrayerView>>((ref) {
  final prayer = ref.watch(settingsProvider.select((s) => s.prayer));
  return ref.watch(clockTickProvider).whenData((now) {
    final method = prayer.method;
    final location = prayer.location;
    final calculator = ref.watch(prayerCalculatorProvider);
    if (method == null || location == null || calculator == null) {
      return PrayerNotConfigured(prayer.missing);
    }
    final localDate = _civil(TimeZoneService.inZone(now, location.timeZoneId));
    final today = ref.watch(prayerTimesForDateProvider(localDate));
    if (today == null) {
      return PrayerUnavailable(
        settings: prayer,
        method: method,
        location: location,
        localDate: localDate,
      );
    }
    final instant = now.toUtc();
    ({Prayer prayer, DateTime time})? next;
    final nextToday = today.nextAt(instant);
    if (nextToday != null) {
      next = (prayer: nextToday, time: today.timeOf(nextToday));
    } else {
      final tomorrow = ref.watch(
        prayerTimesForDateProvider(_addDays(localDate, 1)),
      );
      if (tomorrow != null && instant.isBefore(tomorrow.fajr)) {
        next = (prayer: Prayer.fajr, time: tomorrow.fajr);
      }
    }
    return PrayerReady(
      settings: prayer,
      method: method,
      location: location,
      calculator: calculator,
      localDate: localDate,
      today: today,
      currentToday: today.currentAt(instant),
      next: next,
      remaining: next?.time.difference(instant),
    );
  });
});
