import 'package:athar/core/data/data_providers.dart';
import 'package:athar/core/router/app_routes.dart';

import 'harness.dart';

/// خطوات الحساب من شاشة الحساب نفسها، مشتركة بين اختبارات الأجهزة.
extension AccountUi on AppHarness {
  Future<void> _credentials(String email) async {
    await go(AppRoutes.account);
    await enter('account-email', email);
    await enter('account-password', 'password-123');
  }

  /// ينشئ الحساب ويعيد معرّف صاحبه.
  Future<String> signUpUi(String email) async {
    await _credentials(email);
    await tap(AppHarness.k('account-sign-up'));
    await until(AppHarness.k('account-sync-now'));
    return container.read(currentOwnerIdProvider.future);
  }

  Future<String> signInUi(String email) async {
    await _credentials(email);
    await tap(AppHarness.k('account-sign-in'));
    await until(AppHarness.k('account-sync-now'));
    return container.read(currentOwnerIdProvider.future);
  }

  Future<void> signOutUi() async {
    await go(AppRoutes.account);
    await tap(AppHarness.k('account-sign-out'));
    await until(AppHarness.k('account-email'));
  }

  Future<void> syncNowUi() async {
    await go(AppRoutes.account);
    await tap(AppHarness.k('account-sync-now'));
  }
}
