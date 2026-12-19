import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/hijri_date.dart';

/// تنسيق موحد للوقت والتاريخين حسب اللغة والإعدادات.
class ClockFormat {
  ClockFormat(BuildContext context, this.settings)
      : l10n = AppLocalizations.of(context),
        locale = Localizations.localeOf(context).toLanguageTag(),
        lang = Localizations.localeOf(context).languageCode;

  final AppSettings settings;
  final AppLocalizations l10n;
  final String locale;
  final String lang;

  String time(DateTime t) {
    final seconds = settings.showSeconds ? ':ss' : '';
    final pattern = settings.use24HourClock ? 'HH:mm$seconds' : 'hh:mm$seconds';
    return DateFormat(pattern, locale).format(t);
  }

  /// علامة ص/م (أو AM/PM) في نظام 12 ساعة، وإلا null.
  String? period(DateTime t) =>
      settings.use24HourClock ? null : DateFormat('a', locale).format(t);

  String weekday(DateTime t) => DateFormat.EEEE(locale).format(t);

  String gregorian(DateTime t) =>
      '${DateFormat('d MMMM y', locale).format(t)} ${l10n.gregorianSuffix}';

  String number(int n) => NumberFormat.decimalPattern(locale).format(n);

  /// السنوات تُعرض دون فاصل آلاف (1445 لا 1,445).
  String year(int y) => (NumberFormat.decimalPattern(locale)..turnOffGrouping()).format(y);

  String hijriDay(HijriDate h) => number(h.day);

  String hijriMonth(HijriDate h) => hijriMonthName(h.month, lang);

  String hijriYear(HijriDate h) => '${year(h.year)} ${l10n.hijriSuffix}';

  String hijri(HijriDate h) =>
      '${hijriDay(h)} ${hijriMonth(h)} ${hijriYear(h)}';

  String adjustment() {
    final v = settings.hijriAdjustmentDays;
    return l10n.hijriAdjustment(v > 0 ? '+$v' : '$v');
  }
}
