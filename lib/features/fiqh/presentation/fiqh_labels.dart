import '../../../l10n/generated/app_localizations.dart';
import '../../isnad/data/isnad_repository.dart';

/// مفاتيح الأبواب الثابتة. مفتاح غيرها (من ملف استيراد) يُعرض كما هو.
const fiqhChapterKeys = [
  'taharah',
  'salah',
  'janaiz',
  'zakah',
  'siyam',
  'hajj',
  'muamalat',
  'nikah',
  'talaq',
  'jinayat',
  'hudud',
  'aqdiyah',
  'atimah',
  'ayman',
  'faraid',
  'other',
];

String fiqhChapterLabel(AppLocalizations l, String key) => switch (key) {
  'taharah' => l.fiqhBabTaharah,
  'salah' => l.fiqhBabSalah,
  'janaiz' => l.fiqhBabJanaiz,
  'zakah' => l.fiqhBabZakah,
  'siyam' => l.fiqhBabSiyam,
  'hajj' => l.fiqhBabHajj,
  'muamalat' => l.fiqhBabMuamalat,
  'nikah' => l.fiqhBabNikah,
  'talaq' => l.fiqhBabTalaq,
  'jinayat' => l.fiqhBabJinayat,
  'hudud' => l.fiqhBabHudud,
  'aqdiyah' => l.fiqhBabAqdiyah,
  'atimah' => l.fiqhBabAtimah,
  'ayman' => l.fiqhBabAyman,
  'faraid' => l.fiqhBabFaraid,
  'other' => l.fiqhBabOther,
  _ => key,
};

/// اسم المذهب؛ مفتاح غير الأربعة يُعرض كما أدخله المحرر.
String fiqhSchoolLabel(AppLocalizations l, String key) => switch (key) {
  FiqhSchool.hanafi => l.fiqhSchoolHanafi,
  FiqhSchool.maliki => l.fiqhSchoolMaliki,
  FiqhSchool.shafii => l.fiqhSchoolShafii,
  FiqhSchool.hanbali => l.fiqhSchoolHanbali,
  _ => key,
};

/// قائل القول: المذهب، والعالم إن ذُكر.
String fiqhSpeaker(AppLocalizations l, String? school, String? scholar) =>
    [if (school != null) fiqhSchoolLabel(l, school), ?scholar].join(' — ');

String evidenceKindLabel(AppLocalizations l, String kind) => switch (kind) {
  EvidenceKind.quran => l.fiqhKindQuran,
  EvidenceKind.hadith => l.fiqhKindHadith,
  EvidenceKind.ijma => l.fiqhKindIjma,
  EvidenceKind.qiyas => l.fiqhKindQiyas,
  _ => l.fiqhKindOther,
};
