import 'package:drift/drift.dart';

import '../../../core/database/athar_database.dart';
import '../domain/prayer_settings.dart';
import 'prayer_settings_codec.dart';

/// حفظ إعدادات الصلاة في جدول `user_settings` القائم، بمفاتيح `prayer.*` فقط.
/// لا يغيّر مخطط القاعدة ولا يمس مفاتيح غيره (مثل `tasbeeh.*`).
class PrayerSettingsStore {
  PrayerSettingsStore(this._db);

  final AtharDatabase _db;

  /// `prayer.%`: النقطة حرف عادي في LIKE، ولا يحوي الاسم `_` أو `%`.
  static const _pattern = '$prayerKeyPrefix%';

  Future<DecodedPrayerSettings> load() async {
    final rows = await (_db.select(
      _db.userSettings,
    )..where((t) => t.key.like(_pattern))).get();
    return decodePrayerSettings({for (final r in rows) r.key: r.value});
  }

  /// يستبدل كل مفاتيح الصلاة بالحالة الكاملة في معاملة واحدة،
  /// فلا تبقى حالة نصف محفوظة عند الفشل.
  Future<void> save(PrayerSettings settings) {
    final entries = encodePrayerSettings(settings);
    return _db.transaction(() async {
      await (_db.delete(
        _db.userSettings,
      )..where((t) => t.key.like(_pattern))).go();
      await _db.batch((b) {
        b.insertAll(_db.userSettings, [
          for (final e in entries.entries)
            UserSettingsCompanion.insert(key: e.key, value: e.value),
        ]);
      });
    });
  }

  /// يحذف كل إعدادات الصلاة المحفوظة.
  Future<void> clear() =>
      (_db.delete(_db.userSettings)..where((t) => t.key.like(_pattern))).go();
}
