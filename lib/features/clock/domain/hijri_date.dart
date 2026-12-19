/// تاريخ هجري بسيط (كيان نطاق لا يعتمد على أي مكتبة).
class HijriDate {
  const HijriDate({required this.year, required this.month, required this.day});

  final int year;

  /// من 1 (محرم) إلى 12 (ذو الحجة).
  final int month;
  final int day;

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$year-$month-$day AH';
}

/// أسماء الأشهر الهجرية (أسماء تقويمية، لا محتوى شرعي).
const hijriMonthNamesAr = <String>[
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

const hijriMonthNamesEn = <String>[
  'Muharram',
  'Safar',
  "Rabi' al-Awwal",
  "Rabi' al-Akhir",
  'Jumada al-Ula',
  'Jumada al-Akhirah',
  'Rajab',
  "Sha'ban",
  'Ramadan',
  'Shawwal',
  "Dhu al-Qi'dah",
  'Dhu al-Hijjah',
];

String hijriMonthName(int month, String languageCode) {
  final names = languageCode == 'ar' ? hijriMonthNamesAr : hijriMonthNamesEn;
  return names[month - 1];
}
