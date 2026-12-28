import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../features/quran/data/tanzil_quran.dart';

/// يسجّل بيان ترخيص نص Tanzil كما ورد في آخر الملف نفسه، ليظهر في صفحة
/// التراخيص (شرط الترخيص: يُحفظ البيان في كل نسخة).
void registerContentLicenses() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString(TanzilAssets.text);
    yield LicenseEntryWithLineBreaks(['Tanzil Quran Text'], tanzilNotice(text));
  });
}

/// أسطر البيان (`#`) دون علامة التعليق.
String tanzilNotice(String text) => text
    .split('\n')
    .where((l) => l.startsWith('#'))
    .map((l) => l.replaceFirst(RegExp(r'^#\s?'), ''))
    .join('\n')
    .trim();
