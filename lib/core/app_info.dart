/// معلومات التطبيق الثابتة. يجب أن يطابق [version] قيمة `version` في pubspec.yaml
/// (يتحقق من ذلك اختبار في test/core/app_info_test.dart).
abstract final class AppInfo {
  static const version = '1.0.0+1';
  static const packageName = 'com.athar.islamic';
}
