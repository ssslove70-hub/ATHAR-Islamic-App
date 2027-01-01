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
كل جدول يحوي: `id TEXT (UUID)`, `owner_id`, `created_at`, `updated_at`, `deleted_at NULL`, `version INT`. لا حقل `synced`: ما لم يُدفع بعد هو ما له سجل في `sync_outbox`.

**المنفذ في المخطط v2 (المرحلة 3)** في `lib/core/database/user_data_tables.dart`:
- `bookmarks` و`favorites`: `ref_type` و`ref_key`، وفهرس فريد جزئي على (`owner_id`, `ref_type`, `ref_key`) للسجلات الحية فقط.
- `notes`: `body` حتى 20000 حرف، و`conflict_of` لنسخة التعارض.
- `reading_positions`: `scope` (مثل `quran`) و`ref_key`، وسجل حي واحد لكل نطاق ومستخدم.
- `user_plans`: `kind` و`title` و`payload` (كائن JSON) و`status` (active/paused/done).
- `sync_outbox`: `entity`, `row_id`, `owner_id`, `op` (upsert/delete), `payload` (السجل كاملًا بصيغة JSON), `attempts`, `next_attempt_at`, `last_error`.
- الحذف منطقي دائمًا (`deleted_at`)، وكل تعديل يرفع `version` ويُكتب مع سجله في `sync_outbox` في المعاملة نفسها.
- المستودعات في `lib/core/data/`، كل منها مقيّد بـ `owner_id` واحد لا يرى غيره.
- المقابل السحابي في `supabase/migrations/` بالأعمدة والقيود نفسها، مع فرقين مقصودين: `id` و`owner_id` من نوع `uuid` (و`owner_id` مرتبط بـ `auth.users`)، و`payload` من نوع `jsonb`. `sync_outbox` محلي فقط.
- `payload` في `sync_outbox` هو `toJson()` من Drift: أسماء camelCase والأوقات بالملي ثانية منذ 1970 (UTC). محوّل النقل الفعلي (مع مشروع Supabase) يحوّلها إلى أعمدة SQL.
- معرّف الضيف المحلي UUID v4، فيصلح `owner_id` سحابيًا؛ لكن بيانات الضيف لا تُدفع قبل نقلها إلى حساب (`claimGuestData`).

الجداول التالية مرجع التصميم؛ ما ليس فيه «منفذ» لم يُنشأ بعد.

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

### شجرة الأسانيد (المخطط v3)

`scholarly_sources`، `narrators`، `hadiths`، `isnads`، `madars`، `hadith_relations`، `scholarly_revisions` (كلها SyncedRecord تُزامَن)، و`isnad_positions` فهرس محلي مشتق. الترقية من v2 إضافية وقابلة للتكرار. التفاصيل والضوابط العلمية في docs/ISNAD.md.

### أقوال النقاد وروابط الشيوخ (المخطط v4)

- `critic_statements`: قول ناقد بنصه في راوٍ أو في طريق، بمصدره وموضعه.
- `narrator_links`: شيخ وتلميذ بنص كتب الرجال، منفصل عما يُستنتج من الأسانيد.

كلاهما يُزامَن ويُراجع كبقية المحتوى العلمي. الترقية من v3 إضافية وقابلة للتكرار.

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
content_items(id, kind, ref_key, current_version_id, status, created_at)   -- المنفذ: revision بدل current_version_id (§4.1)
  -- kind: tafsir | dhikr | hadith | fiqh_issue | tajweed_lesson | book_excerpt
  -- status: draft | in_review | approved | rejected | retired
content_versions(id, item_id, body jsonb, source_id, volume, page, author_id, created_at)
approvals(id, version_id, reviewer_id, decision, comment, decided_at)   -- المنفذ: item_id + item_revision وseq للترتيب (§4.1)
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

## 4. سياسات RLS (المنفذة في `supabase/migrations/20261228000000_phase3_user_data.sql`)
- جداول المستخدم (`bookmarks`, `favorites`, `notes`, `reading_positions`, `user_plans`) و`profiles`: صاحب الصف وحده يقرأ ويُدرج ويعدّل (`owner_id = auth.uid()`). لا سياسة حذف: الحذف الفعلي ممنوع، والمنطقي تعديل.
- `anon` لا يصل إلى أي جدول.
- `user_roles`: كل مستخدم يرى أدواره. `tech_admin` يمنح ويسحب الأدوار غير الشرعية لغيره فقط، ولا يمنح `sharia_reviewer` أو `sharia_approver` أو `tech_admin`، ولا يرى بيانات المستخدمين. الأدوار الشرعية تُمنح بصلاحية الخادم بقرار موثق.
- `content_items`: المعتمد للجميع، وغيره للمراجع والمعتمد. المراجع لا يجعل الحالة «معتمد»؛ ذلك للمعتمد وحده.
- `approvals`: يكتبها `sharia_approver` باسمه فقط.
- `has_role(role)`: `security definer` يقرأ أدوار المستخدم الحالي فقط.

### 4.1 حماية الاعتماد الشرعي والأدوار (`supabase/migrations/20261228010000_content_approval_guard.sql`)
RLS لا يُطبَّق على ما يتجاوزه (service_role ومالك القاعدة). لذلك تُطبَّق قواعد الاعتماد بمشغّلات `BEFORE` تعمل مع كل كتابة أيًا كان الدور. دوالها `security definer` بمسار بحث فارغ، ولا يملك العميل تعطيلها: ليس مالك الجداول، وسُحبت منه صلاحية `TRIGGER`.

**دورة المحتوى (`content_items`):**
- يُنشأ مسودة أو قيد المراجعة فقط، ورقم المراجعة `revision = 1` يحدده الخادم ولا يقبله من العميل.
- تعديل `kind` أو `ref_key` يرفع `revision`، فيسقط أي قرار اعتماد سابق.
- **الاعتماد:** لا تصير الحالة `approved` إلا بشرطين:
  - المنفِّذ يحمل `sharia_approver`.
  - آخر قرار في `approvals` لهذه المراجعة نفسها هو `approved`، من حامل `sharia_approver` حاليًا.
  - قرار `changes_requested` أو `rejected` لاحق يلغي موافقة سابقة.
- **المحتوى المعتمد لا يُعدَّل في مكانه، حتى من المعتمد:**
  - سحب الاعتماد (إعادته إلى مسودة أو مراجعة أو رفض أو تقاعد) لـ `sharia_approver` وحده.
  - السحب يرفع `revision`، فيحتاج الاعتماد التالي قرارًا جديدًا.
- **المراجع (`sharia_reviewer`):** يعدّل المسودات وما قيد المراجعة فقط. لا يصل إلى المعتمد (RLS والمشغّل معًا)، ولا يعتمد، ولا يسجل قرارًا.
- المحتوى لا يُحذف بل يُقاعد (`retired`).

**قرارات الاعتماد (`approvals`):**
- سجل إلحاقي: لا تعديل ولا حذف ولا `TRUNCATE`، حتى من الخادم.
- المشغّل يربط القرار بالمراجعة الحالية (`item_revision`) ووقت الخادم (`decided_at`)، ويرفض قرارًا من غير `sharia_approver` أو باسم غيره.

**الأدوار (`user_roles`):**
- لا يغيّر أحد أدواره بنفسه.
- طلبات المستخدمين من التطبيق (`auth.uid()` معروف) لا تمنح ولا تسحب `sharia_reviewer` أو `sharia_approver` أو `tech_admin`، ولو تعطّل RLS.
- الأدوار المميزة تُمنح بالمسار الإداري الموثوق فقط، بقرار موثق ومسجل (انظر التشديد أدناه).
- الأدوار تُمنح أو تُسحب، ولا تُعدَّل في مكانها.
- فصل المهام: `tech_admin` لا يجتمع مع دور شرعي، حتى بمنح من الخادم.

**تشديد المراجعة (`supabase/migrations/20261228020000_approval_hardening.sql`):**
- **لا قرار جديد لمحتوى معتمد:** يُسحب الاعتماد رسميًا أولًا. قرار الاعتماد يقفل صف المحتوى (`FOR UPDATE`)، فيتسلسل مع أي اعتماد أو سحب متزامن.
- **الهوية المصادق عليها فقط:**
  - `public.authenticated_actor()` يعيد `auth.uid()` فقط إذا كان دور الجلسة `authenticated`، وهو الدور الذي تضبطه بوابة Supabase من JWT موقّع.
  - `service_role` أو أي دور يضبط المطالبة بنفسه بلا هوية، فلا يعتمد ولا يسجل قرارًا ولا يمنح دورًا مميزًا.
- **المسار الإداري الموثوق:** المخطط `private` لا يصل إليه `anon` ولا `authenticated` ولا `service_role`.
  - دواله `admin_record_decision` و`admin_grant_role` و`admin_revoke_role` يستدعيها مالك القاعدة فقط (محرر SQL أو ترحيل).
  - تشترط تبريرًا لا يقل عن 10 أحرف، وتسجل الإجراء في `private.trusted_actions` (سجل إلحاقي) مع `session_user` والوقت.
  - المشغّلات تقبل إجراءً بلا هوية فقط إذا سُجّل في المعاملة نفسها للهدف نفسه.
- **فصل المهام كقيد:**
  - `private.role_separation` صف لكل مستخدم بعدّاد لـ `tech_admin` وعدّاد للأدوار الشرعية، وعليه `CHECK (not (tech_admin > 0 and sharia > 0))`.
  - يحدّثه مشغّل `AFTER` بـ `INSERT … ON CONFLICT DO UPDATE` في معاملة المنح نفسها، فمنحان متزامنان يتسلسلان على الصف نفسه ويُرفض الثاني مهما كان مستوى العزل.
  - القيد يعمل حتى لو عُطّل المشغّل التفسيري.

**صلاحيات العميل:** سُحبت `TRUNCATE` و`TRIGGER` و`REFERENCES` من `anon` و`authenticated`، لأن Supabase يمنحها افتراضيًا وRLS لا يمنع `TRUNCATE`.

الاختبار محليًا دون مشروع سحابي: `supabase/tests/run_local.sh` (§5).

### 4.2 شجرة الأسانيد (`supabase/migrations/20261229000000_isnad_module.sql`)

الجداول تناظر المخطط المحلي v3 (انظر docs/ISNAD.md). الحماية:
- المؤلف يكتب باسمه المصادق عليه فقط، ولا يولد سجل معتمدًا.
- المسودات خاصة بصاحبها. المراجع والمعتمد يقرآن ما في المراجعة، والمعتمد مقروء لكل مستخدم مسجل، ولا وصول لـ`anon`.
- `guard_scholarly` (BEFORE، security definer):
  - الاعتماد والرد والسحب لـ`sharia_approver` المصادق عليه (`authenticated_actor`) وحده.
  - لا يقرر في ما كتبه، ولا يغيّر المحتوى مع القرار.
  - الاعتماد من `in_review` فقط، ويشترط المصدر، والحديث يشترط طريقًا معتمدًا.
  - المعتمد مقفل حتى يُسحب، وتعديل المؤلف لما في المراجعة يعيده مسودة.
  - لا حذف فعلي ولا TRUNCATE، و`service_role` لا يعتمد.
- كل قرار يُسجل في `scholarly_revisions`، وهو إلحاقي.

### 4.3 المزامنة (`20270101000000_sync_support.sql`) والجداول v4 (`20270101010000_isnad_critics_links.sql`)

- **`server_updated_at`:** على كل جدول يُزامَن، يضعه محفز الخادم عند كل كتابة.
  - لا يقبل قيمة من العميل.
  - هو مؤشر السحب، ويتحرك بقرار المعتمد أيضًا.
- **`scholarly_withdrawn(since)`:**
  - للمستخدم المسجل فقط.
  - يعيد معرّف وحالة كل ما اعتُمد ثم سُحب أو حُذف، ليزيل كل جهاز نسخته.
- **`critic_statements` و`narrator_links`:**
  - `source_id` إلزامي.
  - الحارس وRLS والسجل كبقية الجداول العلمية.
  - الحارس يسجل الآن مصدر كل سجل له مصدر عند القرار.
- التفاصيل في docs/SYNC.md، وخطوات الإعداد في docs/SUPABASE_SETUP.md.

### 4.4 ربط الآية بالحديث (`20270102000000_ayah_hadith_links.sql`، المخطط v5)

- `ayah_hadith_links`: آية وحديث ربطهما مصدر (تفسير أو تخريج)، و`source_id` إلزامي مع الجزء والصفحة.
- `ayah_key` يُتحقق منه بالطريقة نفسها في كل طبقة:
  - Dart (`isValidAyahKey`) والخادم (`public.is_valid_ayah_key`) يتحققان من الصيغة، ومن أن الآية ضمن عدد آيات سورتها في بيانات Tanzil (`lib/features/quran/domain/ayah_counts.dart`، ويطابقها اختبار مع الملف).
  - SQLite يتحقق من الصيغة (1–3 أرقام على كل جانب، بلا صفر في أولها)، ومن المدى: السورة 1–114، والآية 1–286.
- الحارس وRLS والسجل والسحب كبقية الجداول العلمية.

### 4.5 موسوعة المسائل الفقهية (`20270103000000_fiqh_encyclopedia.sql`، المخطط v6)

- `fiqh_issues` و`fiqh_positions` و`fiqh_evidences` و`fiqh_editorial_notes`. التفاصيل في docs/FIQH_ENCYCLOPEDIA.md §3.
- القول: المذهب أو العالم إلزامي، والنص المنقول إلزامي، و`source_id` إلزامي.
- الدليل:
  - `source_id` إلزامي؛
  - `kind` واحد من `quran` و`hadith` و`ijma` و`qiyas` و`other`؛
  - دليل القرآن بآية صحيحة (`is_valid_ayah_key`)، ودليل الحديث بـ `hadith_id`.
- الحارس وRLS ومنع TRUNCATE وسحب صلاحية anon وختم وقت الخادم كبقية الجداول العلمية. `scholarly_withdrawn` يشمل الجداول الأربعة.
- `fiqh_revisions`: منظور على `scholarly_revisions` (`entity like 'fiqh\_%'`) بـ `security_invoker`، فلا يرى المستخدم إلا ما تسمح به سياسات السجل. ليس جدولًا ثانيًا.
- `favorites.ref_type` يقبل `fiqh_issue`. لم تُوسَّع العلامات ولا الملاحظات.

## 5. الترحيل (Migrations)
- محليًا: `schemaVersion` في Drift مع `MigrationStrategy` واختبار لكل ترقية.
  - لقطة المخطط v1 في `drift_schemas/athar_database/drift_schema_v1.json`، ومساعداتها المولّدة في `test/generated_migrations/`. يختبر `test/core/database/schema_test.dart` أن آخر لقطة تساوي `schemaVersion`، وأن القاعدة الجديدة تطابق اللقطة، وأن بيانات v1 تبقى عند فتحها بالكود الحالي.
  - عند أي رفع للإصدار: `dart run drift_dev schema dump lib/core/database/athar_database.dart drift_schemas/athar_database/` ثم `dart run drift_dev schema generate --data-classes --companions drift_schemas/athar_database/ test/generated_migrations/`، ثم اختبار ترقية لكل إصدار سابق.
  - إعدادات الصلاة لا تحتاج ترقية مخطط: صيغتها رقم داخل الجدول (`prayer.format`).
  - **v6:** إضافة جداول الموسوعة الأربعة وفهارسها، وإعادة بناء `favorites` بـ `TableMigration`، فتُنقل صفوفها كما هي ويقبل قيدها `fiqh_issue`. الخطوة قابلة للتكرار. تختبر `schema_test.dart`:
    - الترقية من قاعدة v5 حقيقية، مع بقاء المفضلة وروابط الآيات؛
    - الترقية المكررة بعد الرجوع إلى v5.
  - **v5:** إضافة `ayah_hadith_links` وفهرسها فقط، بخطوة قابلة للتكرار. تختبر `schema_test.dart` الترقية من قاعدة v4 حقيقية مع بقاء أقوال النقاد، والترقية المكررة، وقيد SQLite بإدخال SQL مباشر.
  - **v2 (المرحلة 3):** إضافة فقط؛ جداول v1 (المسبحة و`user_settings`) لا تُمس. قاعدة من إصدار أحدث تُفتح وتبقى بياناتها كما هي (لا ترقية عكسية تحذف شيئًا).
  - **قاعدة إلزامية لكل ترحيل:** Drift يعيد كتابة `user_version` إلى `schemaVersion` الحالي عند فتح قاعدة بإصدار مختلف. فبعد تثبيت نسخة أقدم ثم العودة إلى الأحدث تُعاد خطوات الترقية على مخطط موجود. لذلك كل خطوة يجب أن تكون قابلة للتكرار: الجداول بـ `IF NOT EXISTS` (يفعله `createTable`)، والفهارس بـ `CREATE INDEX IF NOT EXISTS`، وإضافة عمود بعد التحقق من وجوده. يختبر ذلك «ترقية مكررة بعد الرجوع إلى v1» في `schema_test.dart`.
- سحابيًا: ملفات `supabase/migrations/<timestamp>_<name>.sql` تُراجع في PR.
  - تُختبر محليًا بـ `supabase/tests/run_local.sh`: خادم PostgreSQL مؤقت (15 أو أحدث) يُنشأ في مجلد مؤقت ويُحذف بعده، مع بديل لمخطط `auth` (`stub_auth.sql`)، ثم `rls_test.sql`. لا اتصال خارجي.
  - هذا ضمان جزئي: يُعاد التشغيل على مشروع Supabase الفعلي عند إنشائه.
