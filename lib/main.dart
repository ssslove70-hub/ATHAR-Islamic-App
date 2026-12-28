import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/content_licenses.dart';
import 'core/font_licenses.dart';
import 'features/clock/data/time_zone_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  TimeZoneService.ensureInitialized();
  registerFontLicenses();
  registerContentLicenses();
  runApp(const ProviderScope(child: AtharApp()));
}
