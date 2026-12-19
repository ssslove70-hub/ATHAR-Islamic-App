import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/presentation/settings_controller.dart';
import '../data/time_zone_service.dart';
import '../data/umm_al_qura_converter.dart';
import '../domain/hijri_converter.dart';
import '../domain/hijri_date.dart';

/// مصدر الوقت الحالي — قابل للاستبدال في الاختبارات.
final clockTickProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});

/// سجل التقاويم الهجرية الحسابية المتاحة. لإضافة تقويم جديد (مثل تقويم حسابي
/// جدولي) يكفي تنفيذ [HijriConverter] وتسجيله هنا مع اختبارات مرجعية.
final hijriConvertersProvider = Provider<Map<String, HijriConverter>>((ref) {
  const converters = <HijriConverter>[UmmAlQuraConverter()];
  return {for (final c in converters) c.calendarId: c};
});

/// التقويم المختار في الإعدادات، مع الرجوع إلى أم القرى إن لم يوجد.
final hijriConverterProvider = Provider<HijriConverter>((ref) {
  final id = ref.watch(settingsProvider.select((s) => s.hijriCalendarId));
  final all = ref.watch(hijriConvertersProvider);
  return all[id] ?? const UmmAlQuraConverter();
});

/// لقطة الساعة: الوقت المحلي في المنطقة المختارة والتاريخ الهجري المقابل.
class ClockSnapshot {
  const ClockSnapshot({
    required this.localTime,
    required this.timeZoneId,
    required this.hijri,
  });

  final DateTime localTime;
  final String timeZoneId;

  /// null عندما يقع التاريخ خارج نطاق بيانات التقويم.
  final HijriDate? hijri;
}

/// يُعاد حسابها مع كل نبضة، فيتحدث التاريخان تلقائيًا عند تغيّر اليوم.
final clockSnapshotProvider = Provider<AsyncValue<ClockSnapshot>>((ref) {
  final settings = ref.watch(settingsProvider);
  final converter = ref.watch(hijriConverterProvider);
  return ref.watch(clockTickProvider).whenData((now) {
    final local = TimeZoneService.inZone(now, settings.timeZoneId);
    HijriDate? hijri;
    try {
      hijri = converter.fromGregorian(
        local,
        adjustmentDays: settings.hijriAdjustmentDays,
      );
    } on HijriOutOfRangeException {
      hijri = null;
    }
    return ClockSnapshot(
      localTime: local,
      timeZoneId: settings.timeZoneId,
      hijri: hijri,
    );
  });
});
