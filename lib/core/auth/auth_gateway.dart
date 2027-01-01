import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/ids.dart';
import '../database/athar_database.dart';

/// المستخدم الحالي. [id] هو `owner_id` لكل بياناته المحلية.
@immutable
class AppUser {
  const AppUser({required this.id, required this.isGuest});

  final String id;

  /// ضيف محلي: لا حساب، والبيانات على هذا الجهاز فقط.
  final bool isGuest;

  @override
  bool operator ==(Object other) =>
      other is AppUser && other.id == id && other.isGuest == isGuest;

  @override
  int get hashCode => Object.hash(id, isGuest);
}

/// واجهة المصادقة، مستقلة عن أي مزود.
///
/// التنفيذ الحالي الوحيد [LocalGuestAuth]. محوّل مزود خارجي (Supabase أو
/// غيره) ينفّذ هذه الواجهة نفسها ويضيف طرق الدخول الخاصة به، ثم يستدعي
/// `claimGuestData` عند أول دخول، فلا يتغير شيء في المستودعات.
abstract interface class AuthGateway {
  AppUser get currentUser;

  /// يبث المستخدم الحالي عند كل تغيير.
  Stream<AppUser> get userChanges;

  /// الخروج يعود إلى الضيف المحلي. بيانات الحساب تبقى في القاعدة معزولة
  /// بمعرّفه، ولا يراها الضيف.
  Future<void> signOut();
}

/// الضيف المحلي: معرّف UUID ثابت يُنشأ مرة واحدة ويُحفظ في `user_settings`.
class LocalGuestAuth implements AuthGateway {
  LocalGuestAuth._(this._guest);

  static const guestIdKey = 'account.guest_id';

  final AppUser _guest;
  final _changes = StreamController<AppUser>.broadcast();

  /// يقرأ معرّف الضيف أو ينشئه في معاملة، فلا يُنشأ معرّفان لجهاز واحد.
  static Future<LocalGuestAuth> open(AtharDatabase db) async {
    final id = await db.transaction(() async {
      final row = await (db.select(
        db.userSettings,
      )..where((t) => t.key.equals(guestIdKey))).getSingleOrNull();
      if (row != null && isUuidV4(row.value)) return row.value;
      final fresh = newUuidV4();
      await db
          .into(db.userSettings)
          .insertOnConflictUpdate(
            UserSettingsCompanion.insert(key: guestIdKey, value: fresh),
          );
      return fresh;
    });
    return LocalGuestAuth._(AppUser(id: id, isGuest: true));
  }

  AppUser get guest => _guest;

  @override
  AppUser get currentUser => _guest;

  @override
  Stream<AppUser> get userChanges => _changes.stream;

  @override
  Future<void> signOut() async {}

  Future<void> dispose() => _changes.close();
}
