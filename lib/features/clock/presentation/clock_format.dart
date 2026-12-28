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

  /// الأرقام بنظام الأرقام نفسه الذي يستخدمه DateFormat للغة الحالية
  /// (مثلًا ١١ مارس و ١ رمضان معًا)، حتى لا تختلط الأرقام في البطاقة الواحدة.
  String number(int n) => _digits(n.toString());

  /// عدد عشري بعدد منازل ثابت، بأرقام اللغة وفاصلها العشري (١١٩٫٠).
  String decimal(double v, int fractionDigits) {
    final text = _digits(v.toStringAsFixed(fractionDigits));
    return _zero == 0x30 ? text : text.replaceAll('.', '\u066B');
  }

  /// عدد صحيح بفاصل الآلاف، بأرقام اللغة وفاصلها (٤٬٧٩٠ أو 4,790).
  String grouped(int n) {
    final text = _digits(NumberFormat.decimalPattern('en').format(n));
    return _zero == 0x30 ? text : text.replaceAll(',', '\u066C');
  }

  /// السنوات تُعرض دون فاصل آلاف (1445 لا 1,445).
  String year(int y) => _digits(y.toString());

  /// صفر نظام الأرقام للغة، مأخوذ من DateFormat نفسه.
  late final int _zero = DateFormat('d', locale).format(DateTime(2000, 1, 1)).codeUnitAt(0) - 1;

  String _digits(String ascii) {
    if (_zero == 0x30) return ascii;
    return String.fromCharCodes(
      ascii.codeUnits.map((c) => c >= 0x30 && c <= 0x39 ? _zero + (c - 0x30) : c),
    );
  }

  /// الوقت بدقة الدقيقة دون ثوانٍ (لمواقيت الصلاة)، حسب إعداد 12/24.
  String timeMinutes(DateTime t) => DateFormat(
        settings.use24HourClock ? 'HH:mm' : 'hh:mm',
        locale,
      ).format(t);

  /// مدة بصيغة س:دد:ثث بأرقام اللغة، مثل 1:05:09. السالب يُعرض صفرًا.
  String duration(Duration d) {
    final s = d.isNegative ? 0 : d.inSeconds;
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return _digits('$h:${two(m)}:${two(sec)}');
  }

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
