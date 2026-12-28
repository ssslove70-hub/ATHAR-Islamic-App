import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/code_licenses.dart';
import 'core/content_licenses.dart';
import 'core/database/athar_database.dart';
import 'core/database/database_provider.dart';
import 'core/font_licenses.dart';
import 'features/clock/data/time_zone_service.dart';
import 'features/prayer/data/prayer_settings_store.dart';
import 'features/prayer/presentation/prayer_persistence.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  TimeZoneService.ensureInitialized();
  registerFontLicenses();
  registerContentLicenses();
  registerCodeLicenses();

  // قاعدة الجهاز تُفتح مرة واحدة وتُشارك مع كل المزودات.
  final db = AtharDatabase(openAtharConnection());
  final store = PrayerSettingsStore(db);
  // تُقرأ إعدادات الصلاة قبل أول إطار، بمهلة قصيرة لا تعطّل التشغيل.
  final load = await loadPrayerSettingsSafely(store);

  runApp(
    ProviderScope(
      overrides: [
        atharDatabaseProvider.overrideWithValue(db),
        prayerSettingsStoreProvider.overrideWithValue(store),
        initialPrayerLoadProvider.overrideWithValue(load),
      ],
      child: const AtharApp(),
    ),
  );
}
