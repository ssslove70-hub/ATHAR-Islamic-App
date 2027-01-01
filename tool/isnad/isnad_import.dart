// يفحص ملف استيراد المحتوى العلمي قبل إدخاله (docs/IMPORT.md).
//
//   dart run tool/isnad/isnad_import.dart check <file.json> [...]
//
// يطبع تقرير المراجعة لكل ملف: الأعداد والأخطاء والتنبيهات. رمز الخروج 0 إن
// خلت الملفات كلها من الأخطاء، و1 إن وُجد خطأ، و2 لاستعمال خاطئ. لا يكتب
// شيئًا في أي قاعدة؛ الإدخال الفعلي من شاشة الاستيراد في التطبيق، مسودات.
import 'dart:io';

import 'package:athar/features/isnad/domain/isnad_import_format.dart';

void main(List<String> args) {
  if (args.length < 2 || args.first != 'check') {
    stderr.writeln(
      'usage: dart run tool/isnad/isnad_import.dart check <file.json> [...]',
    );
    exitCode = 2;
    return;
  }
  var failed = false;
  for (final path in args.skip(1)) {
    final file = File(path);
    if (!file.existsSync()) {
      stderr.writeln('$path: not found');
      failed = true;
      continue;
    }
    final report = checkImport(file.readAsStringSync());
    stdout
      ..writeln('== $path')
      ..write(report.describe());
    failed = failed || !report.ok;
  }
  exitCode = failed ? 1 : 0;
}
