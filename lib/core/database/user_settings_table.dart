import 'package:drift/drift.dart';

/// إعدادات محلية بصيغة مفتاح/قيمة (انظر docs/DATABASE.md).
/// تُستخدم الآن لإعدادات المسبحة فقط (مثل `tasbeeh.haptics` و`tasbeeh.sound`)؛
/// إعدادات التطبيق العامة تبقى في الذاكرة حتى الدفعة 1.
class UserSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}
