import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/clock/data/time_zone_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  TimeZoneService.ensureInitialized();
  runApp(const ProviderScope(child: AtharApp()));
}
