# تصميم قاعدة البيانات — ATHAR | أَثَر

قاعدتان: **محلية** (SQLite عبر Drift — مصدر الحقيقة دون إنترنت) و**سحابية** (Supabase Postgres — الحسابات والمزامنة والمحتوى المعتمد وAI).
التنفيذ الفعلي في المرحلة 3؛ هذه الوثيقة هي المخطط المرجعي.

**المنفذ حتى الآن (فرع `claude/athar-prayer-times`، بانتظار المراجعة):** قاعدة SQLite محلية بـ Drift، schemaVersion 1، في الملف `athar.sqlite`، فيها ثلاثة جداول فقط: `tasbeeh_sessions` و`tasbeeh_day_counts` (أساس المسبحة من `35c16ee`، غير مستخدمين بعد) و`user_settings`. الجداول الأخرى أدناه مخطط لم يُنفذ. لا قاعدة سحابية بعد.

## 1. القاعدة المحلية (SQLite / Drift)

### محتوى للقراءة فقط (يُحمَّل من الأصول/الحزم)
| الجدول | الأعمدة الرئيسية | ملاحظات |
|---|---|---|
| `surahs` | `number PK`, `name_ar`, `name_en`, `revelation_type`, `ayah_count` | 114 صفًا |
| `ayahs` | `surah_no`, `ayah_no`, `text_uthmani`, `page`, `juz`, `hizb`, `rub`, PK(`surah_no`,`ayah_no`) | 6236 صفًا؛ لا UPDATE مطلقًا |
| `ayahs_fts` | FTS5 على نص مُطبَّع (بلا تشكيل) | للبحث فقط، لا يُعرض |
| `tafsir_entries` | `tafsir_id`, `surah_no`, `ayah_no`, `text`, `source_id` | مفصول عن النص القرآني |
| `adhkar` | `id`, `category`, `text`, `repeat_count`, `source_id`, `takhrij`, `grade`, `virtue`, `virtue_source_id`, `status` | يُعرض `approved` فقط |
| `hadith` | `id`, `collection`, `book`, `number`, `text_ar`, `narrator`, `grade`, `grade_by`, `source_id` | الدرجة منقولة كما هي |
| `sources` | انظر §3 | بيانات وصفية للمصادر |
| `content_packs` | `id`, `type`, `version`, `sha256`, `installed_at` | إدارة الحزم المنزّلة |

### بيانات المستخدم (قابلة للمزامنة)
كل جدول يحوي: `id TEXT (UUID)`, `updated_at`, `deleted_at NULL`, `version INT`, `synced INT`.

| الجدول | الغرض |
|---|---|
| `bookmarks` | `ref_type` (ayah/hadith/dhikr/book_page), `ref_key` (مثل `2:255`) |
| `favorites` | نفس البنية |
| `notes` | `ref_type`, `ref_key`, `body`, `tags` |
| `reading_position` | آخر موضع قراءة |
| `memorization_plans` | `scope` (سورة/نطاق)، `daily_amount`، `start_date`، `status` |
| `memorization_segments` | مقاطع الخطة وحالة كل مقطع |
| `review_schedule` | `ref_key`, `ease`, `interval_days`, `due_at` (Spaced Repetition) |
| `mistakes` | `ref_key`, `type` (سقط/استبدال/تقديم/تأخير/تجويد), `source` (user/teacher/ai), `confidence` |
| `quiz_results` | نتائج «اختبر حفظي» |
| `journeys`, `journey_tasks` | الرحلات التعليمية |
| `tasbih_counters` | السبحة |
| `user_settings` | مفتاح/قيمة نصيان، المفتاح أساسي. **منفذ.** يحوي اليوم إعدادات الصلاة فقط (§1.1)؛ الإعدادات العامة لاحقًا |
| `saved_location` | `lat`, `lng`, `label`, `source` (gps/manual), `saved_at`. **مؤجل إلى مرحلة المزامنة:** موقع الصلاة اليدوي محفوظ حاليًا في `user_settings` (§1.1) |
| `sync_outbox` | `table`, `row_id`, `op`, `payload`, `attempts` |

### 1.1 إعدادات الصلاة في `user_settings` (الصيغة 1)
كل القيم نصية. الغياب يعني القيمة الافتراضية، والإعدادات الافتراضية لا تكتب أي صف.

| المفتاح | القيمة | الغياب يعني |
|---|---|---|
| `prayer.format` | `1` | لا إعدادات محفوظة |
| `prayer.method` | معرّف الطريقة، مثل `umm_al_qura` | لا طريقة |
| `prayer.madhab` | `standard` / `hanafi` | `standard` (الجمهور) |
| `prayer.high_latitude_rule` | `middle_of_the_night` / `seventh_of_the_night` / `twilight_angle` | تلقائي |
| `prayer.adjust.<fajr…isha>` | عدد صحيح بين −30 و30، ويُحفظ غير الصفر فقط | 0 |
| `prayer.location.latitude` / `.longitude` | بأربع منازل عشرية (نحو 11 م) | لا موقع |
| `prayer.location.time_zone` | معرّف IANA | لا موقع |
| `prayer.location.label` | اسم يكتبه المستخدم | بلا اسم |

- **الكتابة:** معاملة واحدة تحذف `prayer.%` ثم تُدرج الحالة الكاملة، فلا تبقى حالة نصف محفوظة، ولا تُمس مفاتيح أخرى (مثل `tasbeeh.*`).
- **القراءة:** متسامحة. المفتاح المجهول يُتجاهل. القيمة غير الصالحة تُسقط حقلها وحده، ويُبلَّغ المستخدم بلافتة. الموقع كله أو لا شيء: إن فسد أحد حقوله، أو صارت المنطقة الزمنية مجهولة بعد تحديث قاعدة المناطق، يُسقط الموقع كله.
- **صيغة أحدث** (`prayer.format` أكبر من 1، بعد الرجوع إلى إصدار أقدم): يُقرأ ما يفهمه هذا الإصدار من المفاتيح، ويُتجاهل الباقي، ويُبلَّغ المستخدم. **رقم صيغة مفقود أو غير مقروء:** القراءة نفسها مع تنبيه.

## 2. القاعدة السحابية (Postgres / Supabase)

### الهوية والصلاحيات
```sql
profiles(id uuid PK references auth.users, display_name, locale, madhab, created_at)
user_roles(user_id uuid, role app_role, granted_by uuid, granted_at, PRIMARY KEY(user_id, role))
-- app_role: user | teacher | student | researcher | sharia_reviewer | sharia_approver | tech_admin | support
```
- `tech_admin` يدير المستخدمين والبنية، ولا يملك اعتماد المحتوى الشرعي.
- `sharia_approver` يعتمد المحتوى، ولا يملك إدارة المستخدمين أو الإعدادات التقنية.
- يُفرض الفصل بسياسات RLS ودوال `has_role()`.

### المحتوى والتوثيق
```sql
sources(id, title, author, editor, publisher, edition, pub_year, source_type,
        license, license_url, url, notes, created_by, created_at)
content_items(id, kind, ref_key, current_version_id, status, created_at)
  -- kind: tafsir | dhikr | hadith | fiqh_issue | tajweed_lesson | book_excerpt
  -- status: draft | in_review | approved | rejected | retired
content_versions(id, item_id, body jsonb, source_id, volume, page, author_id, created_at)
approvals(id, version_id, reviewer_id, decision, comment, decided_at)
fiqh_issues(id, chapter, title, tahrir, mahal_niza, created_at)
fiqh_opinions(id, issue_id, madhab, opinion, evidence, istidlal, source_id, volume, page)
books(id, source_id, title, volumes, license)
book_pages(id, book_id, volume, page, text, tsv tsvector)
```

### الحلقات
```sql
circles(id, name, teacher_id, visibility, created_at)
circle_members(circle_id, user_id, role, joined_at)
assignments(id, circle_id, student_id, range_from, range_to, type, due_at)
recitation_reviews(id, assignment_id, reviewer_id, grade, notes, created_at)
```

### الذكاء الاصطناعي والبحث
```sql
embeddings(id, content_version_id, chunk_index, chunk_text, embedding vector(N), source_id)
ai_conversations(id, user_id, created_at)
ai_messages(id, conversation_id, role, content jsonb, provider, model, created_at)
ai_citations(id, message_id, source_id, ref_key, volume, page, quote)
ai_reports(id, message_id, user_id, reason, status, handled_by, handled_at)
```

### التدقيق والمزامنة
```sql
audit_log(id, actor_id, action, table_name, row_id, before jsonb, after jsonb, at)
user_sync_<table>  -- نسخ سحابية لجداول المستخدم مع updated_at/deleted_at
```

## 3. البيانات الوصفية للمصدر (إلزامية)
| الحقل | إلزامي | مثال الاستخدام |
|---|---|---|
| اسم الكتاب `title` | نعم | |
| المؤلف `author` | نعم | |
| المحقق `editor` | إن وجد | |
| الناشر `publisher` | إن وجد | |
| الطبعة `edition` | إن وجد | |
| سنة النشر `pub_year` | إن وجد | |
| الجزء/الصفحة | على مستوى الاقتباس | `content_versions.volume/page` |
| نوع المصدر `source_type` | نعم | quran_text, tafsir, hadith_collection, fiqh, adhkar, tajweed... |
| الترخيص `license` | نعم | |
| الرابط `url` | إن وجد | |

لا يُعتمد أي عنصر محتوى دون `source_id` صالح.

## 4. سياسات RLS (أمثلة)
```sql
alter table notes_sync enable row level security;
create policy own_rows on notes_sync using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy approve_only_sharia on approvals for insert
  with check (has_role(auth.uid(), 'sharia_approver'));
```

## 5. الترحيل (Migrations)
- محليًا: `schemaVersion` في Drift مع `MigrationStrategy` واختبار لكل ترقية.
  - لقطة المخطط v1 في `drift_schemas/athar_database/drift_schema_v1.json`، ومساعداتها المولّدة في `test/generated_migrations/`. يختبر `test/core/database/schema_test.dart` أن آخر لقطة تساوي `schemaVersion`، وأن القاعدة الجديدة تطابق اللقطة، وأن بيانات v1 تبقى عند فتحها بالكود الحالي.
  - عند أي رفع للإصدار: `dart run drift_dev schema dump lib/core/database/athar_database.dart drift_schemas/athar_database/` ثم `dart run drift_dev schema generate --data-classes --companions drift_schemas/athar_database/ test/generated_migrations/`، ثم اختبار ترقية لكل إصدار سابق.
  - إعدادات الصلاة لا تحتاج ترقية مخطط: صيغتها رقم داخل الجدول (`prayer.format`).
- سحابيًا: ملفات `supabase/migrations/<timestamp>_<name>.sql` تُراجع في PR.
