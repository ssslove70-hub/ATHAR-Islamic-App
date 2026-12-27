import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('ترخيص adhan-js مضمّن ومسجل في صفحة التراخيص ومطابق لنسخة المرجع', () {
    const path = 'assets/licenses/MIT-adhan-js.txt';
    final text = File(path).readAsStringSync();
    expect(text, contains('The MIT License (MIT)'));
    expect(text, contains('Copyright (c) 2016 Batoul Apps'));
    expect(
      File('test/fixtures/prayer/LICENSE-adhan-js.txt').readAsStringSync(),
      text,
    );
    expect(File('pubspec.yaml').readAsStringSync(), contains('- $path'));
    expect(
      File('lib/core/code_licenses.dart').readAsStringSync(),
      contains("'$path'"),
    );
    expect(
      File('lib/main.dart').readAsStringSync(),
      contains('registerCodeLicenses();'),
    );
  });
}
