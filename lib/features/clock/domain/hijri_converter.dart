import 'hijri_date.dart';

/// يُرمى عندما يقع التاريخ خارج نطاق بيانات التقويم المتاحة.
class HijriOutOfRangeException implements Exception {
  const HijriOutOfRangeException(this.date);
  final DateTime date;

  @override
  String toString() => 'HijriOutOfRangeException: $date';
}

/// واجهة تحويل التاريخ الميلادي إلى هجري.
/// تسمح بإضافة تقاويم حسابية أخرى دون تغيير الواجهات.
abstract interface class HijriConverter {
  /// معرّف التقويم، مثل `umm_al_qura`.
  String get calendarId;

  /// يحوّل التاريخ المدني (السنة/الشهر/اليوم فقط) إلى هجري،
  /// مع تطبيق تعديل [adjustmentDays] (بين -1 و +1 عادةً) لمراعاة اختلاف الرؤية.
  HijriDate fromGregorian(DateTime date, {int adjustmentDays = 0});
}

/// أقصى تعديل يدوي مسموح للتاريخ الهجري.
const maxHijriAdjustmentDays = 1;
