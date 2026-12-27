/// تعديلات بالدقائق تُضاف إلى كل وقت.
class PrayerAdjustments {
  const PrayerAdjustments({
    this.fajr = 0,
    this.sunrise = 0,
    this.dhuhr = 0,
    this.asr = 0,
    this.maghrib = 0,
    this.isha = 0,
  });

  final int fajr;
  final int sunrise;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final int isha;

  static const none = PrayerAdjustments();

  @override
  bool operator ==(Object other) =>
      other is PrayerAdjustments &&
      other.fajr == fajr &&
      other.sunrise == sunrise &&
      other.dhuhr == dhuhr &&
      other.asr == asr &&
      other.maghrib == maghrib &&
      other.isha == isha;

  @override
  int get hashCode => Object.hash(fajr, sunrise, dhuhr, asr, maghrib, isha);
}

/// طريقة تقريب الثواني إلى دقيقة.
enum PrayerRounding {
  /// إلى أقرب دقيقة.
  nearest,

  /// إلى الدقيقة التالية دائمًا.
  up,
}

/// مستوى توثيق الطريقة في اختبارات المرجع، كما في
/// test/fixtures/prayer/README.md. يُعرض للمستخدم بجانب الطريقة.
enum ReferenceLevel {
  /// جدول من الجهة الرسمية أو الجهة صاحبة الطريقة، يطابقه الحساب.
  officialTable,

  /// جدول من مصدر غير رسمي (صحيفة أو تطبيق أو حاسبة أخرى).
  unofficialSource,

  /// لا جدول مرجعي: الزوايا المنشورة فقط.
  none,
}

/// طريقة حساب منشورة: زاويتا الفجر والعشاء أو فاصل العشاء، وتعديلات
/// الجهة الرسمية. القيم من adhan-js (رخصة MIT)، وهي الزوايا المنشورة لكل جهة.
///
/// لا توجد طريقة افتراضية: المستخدم يختار، وتُعرض الطريقة بجانب الأوقات.
class CalculationMethod {
  const CalculationMethod._({
    required this.id,
    required this.fajrAngle,
    required this.referenceLevel,
    this.ishaAngle = 0,
    this.ishaInterval = 0,
    this.maghribAngle = 0,
    this.adjustments = PrayerAdjustments.none,
    this.rounding = PrayerRounding.nearest,
    this.seasonalTwilight = false,
  });

  /// معرّف ثابت للحفظ في الإعدادات.
  final String id;

  /// زاوية الشمس تحت الأفق للفجر.
  final double fajrAngle;

  /// زاوية الشمس تحت الأفق للعشاء، إن لم يكن للعشاء فاصل ثابت.
  final double ishaAngle;

  /// دقائق العشاء بعد المغرب. إن كانت أكبر من صفر لا تُستعمل [ishaAngle].
  final int ishaInterval;

  /// زاوية المغرب تحت الأفق (طريقة طهران وحدها).
  final double maghribAngle;

  /// تعديلات الجهة الرسمية، تُضاف قبل التقريب.
  final PrayerAdjustments adjustments;

  final PrayerRounding rounding;

  /// حدود موسمية للفجر والعشاء بدل أجزاء الليل (لجنة رؤية الهلال).
  final bool seasonalTwilight;

  /// مستوى توثيق الطريقة في اختبارات المرجع.
  final ReferenceLevel referenceLevel;

  /// رابطة العالم الإسلامي.
  static const muslimWorldLeague = CalculationMethod._(
    id: 'muslim_world_league',
    referenceLevel: ReferenceLevel.none,
    fajrAngle: 18,
    ishaAngle: 17,
    adjustments: PrayerAdjustments(dhuhr: 1),
  );

  /// الهيئة المصرية العامة للمساحة.
  static const egyptian = CalculationMethod._(
    id: 'egyptian',
    referenceLevel: ReferenceLevel.none,
    fajrAngle: 19.5,
    ishaAngle: 17.5,
    adjustments: PrayerAdjustments(dhuhr: 1),
  );

  /// جامعة العلوم الإسلامية، كراتشي.
  static const karachi = CalculationMethod._(
    id: 'karachi',
    referenceLevel: ReferenceLevel.none,
    fajrAngle: 18,
    ishaAngle: 18,
    adjustments: PrayerAdjustments(dhuhr: 1),
  );

  /// أم القرى، مكة المكرمة: العشاء بعد المغرب بـ 90 دقيقة.
  ///
  /// لا تُطبَّق الـ 120 دقيقة في رمضان تلقائيًا، لأن ملف المرجع الرسمي لا
  /// يغطي أيام رمضان. يمكن للمستخدم ضبطها بتعديل العشاء.
  static const ummAlQura = CalculationMethod._(
    id: 'umm_al_qura',
    referenceLevel: ReferenceLevel.officialTable,
    fajrAngle: 18.5,
    ishaInterval: 90,
  );

  /// الهيئة العامة للشؤون الإسلامية والأوقاف، الإمارات.
  static const dubai = CalculationMethod._(
    id: 'dubai',
    referenceLevel: ReferenceLevel.officialTable,
    fajrAngle: 18.2,
    ishaAngle: 18.2,
    adjustments: PrayerAdjustments(sunrise: -3, dhuhr: 3, asr: 1, maghrib: 3),
  );

  /// لجنة رؤية الهلال (Moonsighting Committee).
  static const moonsightingCommittee = CalculationMethod._(
    id: 'moonsighting_committee',
    referenceLevel: ReferenceLevel.officialTable,
    fajrAngle: 18,
    ishaAngle: 18,
    adjustments: PrayerAdjustments(dhuhr: 5, maghrib: 3),
    seasonalTwilight: true,
  );

  /// الجمعية الإسلامية لأمريكا الشمالية (ISNA).
  static const northAmerica = CalculationMethod._(
    id: 'north_america',
    referenceLevel: ReferenceLevel.none,
    fajrAngle: 15,
    ishaAngle: 15,
    adjustments: PrayerAdjustments(dhuhr: 1),
  );

  /// وزارة الأوقاف، الكويت.
  static const kuwait = CalculationMethod._(
    id: 'kuwait',
    referenceLevel: ReferenceLevel.unofficialSource,
    fajrAngle: 18,
    ishaAngle: 17.5,
  );

  /// وزارة الأوقاف، قطر: العشاء بعد المغرب بـ 90 دقيقة.
  static const qatar = CalculationMethod._(
    id: 'qatar',
    referenceLevel: ReferenceLevel.officialTable,
    fajrAngle: 18,
    ishaInterval: 90,
  );

  /// مجلس الشؤون الإسلامية، سنغافورة.
  static const singapore = CalculationMethod._(
    id: 'singapore',
    referenceLevel: ReferenceLevel.officialTable,
    fajrAngle: 20,
    ishaAngle: 18,
    adjustments: PrayerAdjustments(dhuhr: 1),
    rounding: PrayerRounding.up,
  );

  /// رئاسة الشؤون الدينية، تركيا (Diyanet).
  static const turkey = CalculationMethod._(
    id: 'turkey',
    referenceLevel: ReferenceLevel.unofficialSource,
    fajrAngle: 18,
    ishaAngle: 17,
    adjustments: PrayerAdjustments(sunrise: -7, dhuhr: 5, asr: 4, maghrib: 7),
  );

  /// معهد الجيوفيزياء، جامعة طهران.
  static const tehran = CalculationMethod._(
    id: 'tehran',
    referenceLevel: ReferenceLevel.unofficialSource,
    fajrAngle: 17.7,
    ishaAngle: 14,
    maghribAngle: 4.5,
  );

  static const values = <CalculationMethod>[
    muslimWorldLeague,
    egyptian,
    karachi,
    ummAlQura,
    dubai,
    moonsightingCommittee,
    northAmerica,
    kuwait,
    qatar,
    singapore,
    turkey,
    tehran,
  ];

  /// الطريقة بمعرّفها، أو null إن لم تكن معروفة.
  static CalculationMethod? byId(String id) {
    for (final method in values) {
      if (method.id == id) return method;
    }
    return null;
  }

  @override
  String toString() => 'CalculationMethod($id)';
}
