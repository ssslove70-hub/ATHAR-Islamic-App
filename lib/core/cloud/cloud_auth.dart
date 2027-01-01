import 'dart:async';
import 'dart:convert';

import 'package:supabase/supabase.dart';

import '../auth/auth_gateway.dart';
import '../data/guest_claim.dart';
import '../database/athar_database.dart';
import 'cloud_errors.dart';

enum SignInOutcome {
  signedIn,

  /// أُنشئ الحساب وينتظر تأكيد البريد (إعداد المشروع). لا جلسة بعد.
  confirmEmail,
}

/// حساب Supabase بالبريد وكلمة المرور، فوق الضيف المحلي.
///
/// - بلا جلسة: المستخدم هو الضيف المحلي كما في [LocalGuestAuth].
/// - عند الدخول: تُنقل بيانات الضيف إلى الحساب بـ[claimGuestData] في معاملة
///   واحدة، ثم يصير الحساب صاحب البيانات.
/// - الجلسة تُحفظ في `user_settings` (تخزين التطبيق الخاص) وتُستعاد دون
///   شبكة، فيعمل الحساب دون اتصال. رمز التحديث يُستعمل عند المزامنة فقط.
/// - كلمة المرور لا تُحفظ أبدًا.
class CloudAuth implements AuthGateway {
  CloudAuth._(this.db, this.client, this.guestAuth);

  static const sessionKey = 'account.session';

  final AtharDatabase db;
  final SupabaseClient client;
  final LocalGuestAuth guestAuth;
  final _changes = StreamController<AppUser>.broadcast();
  StreamSubscription<AuthState>? _sub;

  static Future<CloudAuth> open(AtharDatabase db, SupabaseClient client) async {
    final auth = CloudAuth._(db, client, await LocalGuestAuth.open(db));
    final stored = await auth._read();
    if (stored != null) {
      try {
        await client.auth.setInitialSession(stored);
      } on Object {
        // جلسة تالفة: يعود الجهاز ضيفًا، وبيانات الحساب تبقى في القاعدة.
        await auth._clear();
      }
    }
    auth._sub = client.auth.onAuthStateChange.listen(auth._onAuth);
    return auth;
  }

  @override
  AppUser get currentUser {
    final u = client.auth.currentUser;
    return u == null ? guestAuth.guest : AppUser(id: u.id, isGuest: false);
  }

  String? get email => client.auth.currentUser?.email;

  @override
  Stream<AppUser> get userChanges => _changes.stream;

  Future<SignInOutcome> signUp(String email, String password) =>
      _enter(() => client.auth.signUp(email: email.trim(), password: password));

  Future<SignInOutcome> signIn(String email, String password) => _enter(
    () =>
        client.auth.signInWithPassword(email: email.trim(), password: password),
  );

  Future<SignInOutcome> _enter(Future<AuthResponse> Function() call) async {
    final res = await guardCloud(call);
    final session = res.session;
    final user = res.user;
    if (session == null || user == null) return SignInOutcome.confirmEmail;
    await _save(session);
    await claimGuestData(db, guestId: guestAuth.guest.id, accountId: user.id);
    _changes.add(currentUser);
    return SignInOutcome.signedIn;
  }

  /// يجدد رمز الدخول إن انتهى، قبل أي مزامنة. دون شبكة: [SyncOffline].
  Future<void> ensureFreshSession() async {
    final s = client.auth.currentSession;
    if (s == null || !s.isExpired) return;
    final res = await guardCloud(() => client.auth.refreshSession());
    if (res.session != null) await _save(res.session!);
  }

  /// الخروج محلي أولًا: تُمسح الجلسة من الجهاز ولو لم تصل الشبكة.
  @override
  Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } on Object {
      // لا شبكة: تنتهي الجلسة على الخادم بانتهاء رمزها.
    }
    await _clear();
    _changes.add(currentUser);
  }

  void _onAuth(AuthState s) {
    switch (s.event) {
      case AuthChangeEvent.tokenRefreshed:
        if (s.session != null) unawaited(_save(s.session!));
      case AuthChangeEvent.signedOut:
        unawaited(_clear());
        _changes.add(currentUser);
      default:
        break;
    }
  }

  Future<String?> _read() async => (await (db.select(
    db.userSettings,
  )..where((t) => t.key.equals(sessionKey))).getSingleOrNull())?.value;

  Future<void> _save(Session s) => db
      .into(db.userSettings)
      .insertOnConflictUpdate(
        UserSettingsCompanion.insert(
          key: sessionKey,
          value: jsonEncode(s.toJson()),
        ),
      );

  Future<void> _clear() =>
      (db.delete(db.userSettings)..where((t) => t.key.equals(sessionKey))).go();

  Future<void> dispose() async {
    await _sub?.cancel();
    await _changes.close();
    client.auth.dispose();
  }
}
