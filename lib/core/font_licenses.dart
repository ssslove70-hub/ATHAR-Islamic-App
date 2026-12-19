import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// يسجّل تراخيص الخطوط المضمّنة لتظهر في صفحة التراخيص.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (name, asset) in const [
      ('Noto Sans Arabic', 'assets/fonts/OFL-NotoSansArabic.txt'),
      ('Noto Naskh Arabic', 'assets/fonts/OFL-NotoNaskhArabic.txt'),
      ('Amiri', 'assets/fonts/OFL-Amiri.txt'),
    ]) {
      final text = await rootBundle.loadString(asset);
      yield LicenseEntryWithLineBreaks([name], text);
    }
  });
}
