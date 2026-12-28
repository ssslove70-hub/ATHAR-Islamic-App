import 'package:athar/app.dart';
import 'package:athar/features/clock/presentation/clock_providers.dart';
import 'package:athar/features/prayer/data/prayer_settings_codec.dart';
import 'package:athar/features/prayer/data/prayer_settings_store.dart';
import 'package:athar/features/prayer/domain/prayer_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 2024-03-11 09:00 UTC = 11:00 بتوقيت غزة = 1 رمضان 1445 (أم القرى).
final fixedNow = DateTime.utc(2024, 3, 11, 9);

/// حاوية مزودات بساعة ثابتة، ليتحكم الاختبار بالإعدادات والموجّه.
ProviderContainer makeContainer({List<Override> overrides = const []}) {
  final container = ProviderContainer(
    overrides: [
      clockTickProvider.overrideWith((ref) => Stream.value(fixedNow)),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Widget appFor(ProviderContainer container) =>
    UncontrolledProviderScope(container: container, child: const AtharApp());

/// مقاس هاتف 360×780 (الافتراضي في الاختبارات 800×600 يُعد لوحيًا).
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

/// مقاس لوحي 1280×800.
void useTabletSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(2560, 1600);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
}

/// مخزن إعدادات صلاة في الذاكرة يكتمل فورًا، لصور Golden: تظهر حالة
/// «محفوظ» كما يراها المستخدم، دون قاعدة على القرص.
class InstantPrayerStore implements PrayerSettingsStore {
  Map<String, String> rows = const {};

  @override
  Future<DecodedPrayerSettings> load() async => decodePrayerSettings(rows);

  @override
  Future<void> save(PrayerSettings settings) async =>
      rows = encodePrayerSettings(settings);

  @override
  Future<void> clear() async => rows = const {};
}
