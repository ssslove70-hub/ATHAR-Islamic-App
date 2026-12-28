import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../domain/calculation_method.dart';
import '../domain/high_latitude_rule.dart';
import '../domain/madhab.dart';
import '../domain/prayer_times.dart';

/// أسماء ونصوص مترجمة لعناصر المواقيت.
extension PrayerLabels on AppLocalizations {
  String prayerName(Prayer p) => switch (p) {
    Prayer.fajr => prayerFajr,
    Prayer.sunrise => prayerSunrise,
    Prayer.dhuhr => prayerDhuhr,
    Prayer.asr => prayerAsr,
    Prayer.maghrib => prayerMaghrib,
    Prayer.isha => prayerIsha,
  };

  String methodName(CalculationMethod m) => switch (m.id) {
    'muslim_world_league' => methodMuslimWorldLeague,
    'egyptian' => methodEgyptian,
    'karachi' => methodKarachi,
    'umm_al_qura' => methodUmmAlQura,
    'dubai' => methodDubai,
    'moonsighting_committee' => methodMoonsightingCommittee,
    'north_america' => methodNorthAmerica,
    'kuwait' => methodKuwait,
    'qatar' => methodQatar,
    'singapore' => methodSingapore,
    'turkey' => methodTurkey,
    'tehran' => methodTehran,
    _ => m.id,
  };

  String referenceLevelText(ReferenceLevel level) => switch (level) {
    ReferenceLevel.officialTable => prayerRefOfficial,
    ReferenceLevel.unofficialSource => prayerRefUnofficial,
    ReferenceLevel.none => prayerRefNone,
  };

  String asrName(AsrMadhab m) => switch (m) {
    AsrMadhab.standard => asrStandard,
    AsrMadhab.hanafi => asrHanafi,
  };

  /// null: القاعدة التلقائية.
  String highLatitudeName(HighLatitudeRule? rule) => switch (rule) {
    null => highLatitudeAuto,
    HighLatitudeRule.middleOfTheNight => highLatitudeMiddle,
    HighLatitudeRule.seventhOfTheNight => highLatitudeSeventh,
    HighLatitudeRule.twilightAngle => highLatitudeTwilight,
  };
}

/// أيقونة كل وقت (كما في الواجهة السابقة).
IconData prayerIcon(Prayer p) => switch (p) {
  Prayer.fajr => Icons.nights_stay_outlined,
  Prayer.sunrise => Icons.wb_twilight_rounded,
  Prayer.dhuhr => Icons.wb_sunny_outlined,
  Prayer.asr => Icons.light_mode_outlined,
  Prayer.maghrib => Icons.brightness_4_outlined,
  Prayer.isha => Icons.bedtime_outlined,
};

/// أيقونة مستوى التوثيق.
IconData referenceLevelIcon(ReferenceLevel level) => switch (level) {
  ReferenceLevel.officialTable => Icons.verified_outlined,
  ReferenceLevel.unofficialSource => Icons.info_outline_rounded,
  ReferenceLevel.none => Icons.warning_amber_rounded,
};
