/// قاعدة تقييد الفجر والعشاء في خطوط العرض العالية، حين تطول الليالي أو
/// لا تبلغ الشمس زاوية الفجر أو العشاء.
enum HighLatitudeRule {
  /// لا يبتعد الفجر عن الشروق ولا العشاء عن الغروب أكثر من نصف الليل.
  middleOfTheNight,

  /// الحد سُبع الليل.
  seventhOfTheNight,

  /// الحد جزء من الليل نسبته زاوية الطريقة مقسومة على 60.
  twilightAngle;

  /// نسبتا الليل للفجر والعشاء.
  ({double fajr, double isha}) nightPortions({
    required double fajrAngle,
    required double ishaAngle,
  }) => switch (this) {
    middleOfTheNight => (fajr: 1 / 2, isha: 1 / 2),
    seventhOfTheNight => (fajr: 1 / 7, isha: 1 / 7),
    twilightAngle => (fajr: fajrAngle / 60, isha: ishaAngle / 60),
  };
}
