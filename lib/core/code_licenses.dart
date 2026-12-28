import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// يسجّل تراخيص الشيفرة المنقولة إلى التطبيق لتظهر في صفحة التراخيص.
void registerCodeLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (name, asset) in const [
      // خوارزمية مواقيت الصلاة في lib/features/prayer/domain/.
      ('adhan-js', 'assets/licenses/MIT-adhan-js.txt'),
    ]) {
      final text = await rootBundle.loadString(asset);
      yield LicenseEntryWithLineBreaks([name], text);
    }
  });
}
