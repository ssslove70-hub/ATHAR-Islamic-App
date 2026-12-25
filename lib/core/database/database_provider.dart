import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'athar_database.dart';

/// اسم ملف قاعدة البيانات داخل مجلد دعم التطبيق.
const atharDatabaseFileName = 'athar.sqlite';

/// اتصال كسول بملف قاعدة البيانات المحلي (يُفتح عند أول استعلام، في Isolate منفصل).
QueryExecutor openAtharConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationSupportDirectory();
    final file = File(p.join(dir.path, atharDatabaseFileName));
    return NativeDatabase.createInBackground(file);
  });
}

/// قاعدة البيانات المشتركة. في الاختبارات تُستبدل بـ
/// `AtharDatabase(NativeDatabase.memory())` عبر overrideWithValue.
final atharDatabaseProvider = Provider<AtharDatabase>((ref) {
  final db = AtharDatabase(openAtharConnection());
  ref.onDispose(db.close);
  return db;
});
