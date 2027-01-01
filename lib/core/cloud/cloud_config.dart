import 'package:flutter/foundation.dart';

/// إعداد الاتصال بـSupabase. القيم تُمرَّر عند البناء فقط:
///
/// `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
///
/// لا قيمة في المستودع. المفتاح العام (anon) وحده يدخل التطبيق، والحماية في
/// سياسات RLS والحراس على الخادم. مفتاح `service_role` وأي سر آخر لا يوضع
/// في التطبيق أبدًا. بلا قيم يبقى التطبيق محليًا كما هو (ضيف فقط).
@immutable
class CloudConfig {
  const CloudConfig({required this.url, required this.anonKey});

  static const fromEnvironment = CloudConfig(
    url: String.fromEnvironment('SUPABASE_URL'),
    anonKey: String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  final String url;
  final String anonKey;

  /// يُقبل عنوان https فقط (أو localhost للتطوير)، ومفتاح غير فارغ.
  bool get isConfigured {
    if (anonKey.isEmpty) return false;
    final u = Uri.tryParse(url);
    if (u == null || u.host.isEmpty || u.path.replaceAll('/', '').isNotEmpty) {
      return false;
    }
    return u.scheme == 'https' ||
        (u.scheme == 'http' &&
            (u.host == 'localhost' || u.host == '127.0.0.1'));
  }
}
