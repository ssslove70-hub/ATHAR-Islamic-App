-- اختبارات RLS: كل تأكيد يرفع استثناء عند الإخفاق، فيتوقف التشغيل.
\set ON_ERROR_STOP on
\set QUIET on

-- مستخدمون ثابتون للاختبار.
insert into auth.users values
  ('00000000-0000-4000-8000-00000000000a'),  -- أ
  ('00000000-0000-4000-8000-00000000000b'),  -- ب
  ('00000000-0000-4000-8000-0000000000ad'),  -- tech_admin
  ('00000000-0000-4000-8000-0000000000e1'),  -- sharia_reviewer
  ('00000000-0000-4000-8000-0000000000e2');  -- sharia_approver
-- الأدوار المميزة تُمنح بالمسار الإداري الموثوق فقط (مالك القاعدة، بتبرير
-- مسجل في private.trusted_actions).
select private.admin_grant_role('00000000-0000-4000-8000-0000000000ad', 'tech_admin', 'تعيين المشرف التقني للاختبار');
select private.admin_grant_role('00000000-0000-4000-8000-0000000000e1', 'sharia_reviewer', 'تعيين المراجع الشرعي للاختبار');
select private.admin_grant_role('00000000-0000-4000-8000-0000000000e2', 'sharia_approver', 'تعيين المعتمد الشرعي للاختبار');

create function pg_temp.as_user(u text) returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claim.sub', u, false);
  execute 'set role authenticated';
end $$;

create function pg_temp.expect_denied(stmt text, label text) returns void
language plpgsql as $$
begin
  begin
    execute stmt;
  exception when insufficient_privilege or check_violation or not_null_violation then
    raise notice 'ok: %', label;
    return;
  end;
  raise exception 'FAIL (not denied): %', label;
end $$;

create function pg_temp.expect_count(q text, n int, label text) returns void
language plpgsql as $$
declare c int;
begin
  execute 'select count(*) from (' || q || ') s' into c;
  if c <> n then raise exception 'FAIL %: expected % rows, got %', label, n, c; end if;
  raise notice 'ok: %', label;
end $$;

create function pg_temp.expect_affected(stmt text, n int, label text) returns void
language plpgsql as $$
declare c int;
begin
  execute stmt;
  get diagnostics c = row_count;
  if c <> n then raise exception 'FAIL %: expected % rows affected, got %', label, n, c; end if;
  raise notice 'ok: %', label;
end $$;

grant execute on all functions in schema pg_temp to authenticated, anon;

-- ---------------------------------------------------- بيانات المستخدم
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
insert into public.bookmarks (id, created_at, updated_at, ref_type, ref_key)
  values ('10000000-0000-4000-8000-000000000001', now(), now(), 'ayah', '2:255');
insert into public.notes (id, created_at, updated_at, ref_type, ref_key, body)
  values ('20000000-0000-4000-8000-000000000001', now(), now(), 'ayah', '2:255', 'خاصة');
insert into public.favorites (id, owner_id, created_at, updated_at, ref_type, ref_key)
  values ('30000000-0000-4000-8000-000000000001', auth.uid(), now(), now(), 'dhikr', 'm:1');
insert into public.reading_positions (id, created_at, updated_at, scope, ref_key)
  values ('40000000-0000-4000-8000-000000000001', now(), now(), 'quran', '2:255');
insert into public.user_plans (id, created_at, updated_at, kind, title, payload, status)
  values ('50000000-0000-4000-8000-000000000001', now(), now(), 'k', 'خطة', '{}', 'active');
select pg_temp.expect_count('select * from public.bookmarks', 1, 'A sees own bookmark');
select pg_temp.expect_denied($$insert into public.bookmarks (id, owner_id, created_at, updated_at, ref_type, ref_key)
  values ('10000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-00000000000b', now(), now(), 'ayah', '1:1')$$,
  'A cannot insert a row owned by B');
select pg_temp.expect_denied($$update public.notes set owner_id = '00000000-0000-4000-8000-00000000000b'$$,
  'A cannot hand a note to B');
select pg_temp.expect_affected('delete from public.notes', 0, 'A cannot hard-delete own note');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count('select * from public.bookmarks', 0, 'B does not see A bookmarks');
select pg_temp.expect_count('select * from public.notes', 0, 'B does not see A notes');
select pg_temp.expect_count('select * from public.favorites', 0, 'B does not see A favorites');
select pg_temp.expect_count('select * from public.reading_positions', 0, 'B does not see A positions');
select pg_temp.expect_count('select * from public.user_plans', 0, 'B does not see A plans');
do $$ declare n int; begin
  update public.notes set body = 'اختراق' where id = '20000000-0000-4000-8000-000000000001';
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'FAIL: B updated A note'; end if;
  raise notice 'ok: B cannot update A note';
end $$;
-- ب يضيف المرجع نفسه: القيد الفريد لكل مستخدم.
insert into public.bookmarks (id, created_at, updated_at, ref_type, ref_key)
  values ('10000000-0000-4000-8000-000000000003', now(), now(), 'ayah', '2:255');
reset role;

select pg_temp.expect_count($$select * from public.notes where body = 'خاصة'$$, 1, 'A note intact');

-- لا علامتان حيتان للمرجع نفسه للمستخدم نفسه.
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
do $$ begin
  insert into public.bookmarks (id, created_at, updated_at, ref_type, ref_key)
    values ('10000000-0000-4000-8000-000000000004', now(), now(), 'ayah', '2:255');
  raise exception 'FAIL: duplicate live bookmark accepted';
exception when unique_violation then raise notice 'ok: one live ref per owner';
end $$;
-- الحذف المنطقي ثم إعادة الإضافة مسموح.
update public.bookmarks set deleted_at = now(), version = version + 1
  where id = '10000000-0000-4000-8000-000000000001';
insert into public.bookmarks (id, created_at, updated_at, ref_type, ref_key)
  values ('10000000-0000-4000-8000-000000000004', now(), now(), 'ayah', '2:255');
select pg_temp.expect_denied($$insert into public.user_plans (id, created_at, updated_at, kind, title, payload, status)
  values ('50000000-0000-4000-8000-000000000002', now(), now(), 'k', 't', '[]', 'active')$$,
  'plan payload must be an object');
reset role;

-- ------------------------------------------------------------- anon
set role anon;
select pg_temp.expect_denied('select * from public.bookmarks', 'anon cannot read bookmarks');
select pg_temp.expect_denied('select * from public.profiles', 'anon cannot read profiles');
select pg_temp.expect_denied('select * from public.content_items', 'anon cannot read content');
reset role;

-- --------------------------------------------------------- الملف الشخصي
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
insert into public.profiles (id, display_name) values (auth.uid(), 'أ');
select pg_temp.expect_denied($$insert into public.profiles (id) values ('00000000-0000-4000-8000-00000000000b')$$,
  'A cannot create B profile');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count('select * from public.profiles', 0, 'B does not see A profile');
reset role;

-- ------------------------------------------------------------ الأدوار
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values (auth.uid(), 'tech_admin', auth.uid())$$, 'user cannot grant self tech_admin');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values (auth.uid(), 'sharia_approver', auth.uid())$$, 'user cannot grant self sharia_approver');
select pg_temp.expect_count('select * from public.user_roles', 0, 'A sees only own roles (none)');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-0000000000ad');
insert into public.user_roles (user_id, role, granted_by)
  values ('00000000-0000-4000-8000-00000000000b', 'teacher', auth.uid());
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values ('00000000-0000-4000-8000-00000000000b', 'sharia_approver', auth.uid())$$,
  'tech_admin cannot grant sharia_approver');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values ('00000000-0000-4000-8000-00000000000b', 'sharia_reviewer', auth.uid())$$,
  'tech_admin cannot grant sharia_reviewer');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values ('00000000-0000-4000-8000-00000000000b', 'tech_admin', auth.uid())$$,
  'tech_admin cannot grant tech_admin');
select pg_temp.expect_affected($$delete from public.user_roles where role = 'sharia_approver'$$,
  0, 'tech_admin cannot revoke sharia_approver');
select pg_temp.expect_affected($$delete from public.user_roles where role = 'teacher'$$,
  1, 'tech_admin can revoke a non-sharia role');
insert into public.user_roles (user_id, role, granted_by)
  values ('00000000-0000-4000-8000-00000000000b', 'teacher', auth.uid());
select pg_temp.expect_count('select * from public.bookmarks', 0, 'tech_admin cannot read user bookmarks');
select pg_temp.expect_count('select * from public.notes', 0, 'tech_admin cannot read user notes');
select pg_temp.expect_denied($$insert into public.content_items (kind, ref_key) values ('tafsir', '1:1')$$,
  'tech_admin cannot create content');
select pg_temp.expect_denied($$insert into public.approvals (item_id, decision)
  values (gen_random_uuid(), 'approved')$$, 'tech_admin cannot approve');
reset role;

-- ----------------------------------------------- المحتوى واعتماده
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e1');
insert into public.content_items (id, kind, ref_key, status)
  values ('60000000-0000-4000-8000-000000000001', 'tafsir', '1:1', 'in_review');
select pg_temp.expect_denied($$insert into public.content_items (kind, ref_key, status)
  values ('tafsir', '1:2', 'approved')$$, 'reviewer cannot insert approved content');
select pg_temp.expect_denied($$update public.content_items set status = 'approved'
  where id = '60000000-0000-4000-8000-000000000001'$$, 'reviewer cannot approve content');
select pg_temp.expect_denied($$insert into public.approvals (item_id, decision)
  values ('60000000-0000-4000-8000-000000000001', 'approved')$$, 'reviewer cannot record an approval');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_count('select * from public.content_items', 0, 'user does not see unapproved content');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
insert into public.approvals (item_id, decision)
  values ('60000000-0000-4000-8000-000000000001', 'approved');
update public.content_items set status = 'approved' where id = '60000000-0000-4000-8000-000000000001';
select pg_temp.expect_denied($$insert into public.approvals (item_id, reviewer_id, decision)
  values ('60000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-0000000000e1', 'approved')$$,
  'approver cannot sign for someone else');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_count('select * from public.content_items', 1, 'user sees approved content');
select pg_temp.expect_count('select * from public.approvals', 0, 'user does not see approvals');
reset role;

-- ======================================== حماية الاعتماد الشرعي
-- أدوار للاختبار: e3 مراجع ومعتمد معًا؛ لا حاجة لها إلا لحالة العزل أدناه.
-- «خدمة» = service_role دون مستخدم (auth.uid() فارغ) ويتجاوز RLS كما في
-- Supabase: يثبت أن القواعد لا تُتجاوز باستدعاء SQL مباشر.
-- «مالك» = مالك القاعدة، للإعداد فقط.
create function pg_temp.as_service() returns void language plpgsql as $$
begin
  execute 'reset role';
  perform set_config('request.jwt.claim.sub', '', false);
  execute 'set role service_role';
end $$;
create function pg_temp.as_owner() returns void language plpgsql as $$
begin
  execute 'reset role';
  perform set_config('request.jwt.claim.sub', '', false);
end $$;

create function pg_temp.expect_status(item text, st text, label text) returns void
language plpgsql as $$
declare cur text;
begin
  select status into cur from public.content_items where id = item::uuid;
  if cur is distinct from st then raise exception 'FAIL %: status %, expected %', label, cur, st; end if;
  raise notice 'ok: %', label;
end $$;
grant execute on all functions in schema pg_temp to authenticated, anon;

-- العنصر 1 معتمد من الأقسام السابقة (المراجعة 1).
select pg_temp.as_service();
select pg_temp.expect_count($$select * from public.content_items
  where id = '60000000-0000-4000-8000-000000000001' and status = 'approved' and revision = 1$$,
  1, 'item 1 approved at revision 1 with a recorded decision');

-- --- المراجع والمحتوى المعتمد
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e1');
select pg_temp.expect_affected($$update public.content_items set ref_key = '9:9'
  where id = '60000000-0000-4000-8000-000000000001'$$, 0, 'reviewer cannot edit approved content');
select pg_temp.expect_affected($$update public.content_items set status = 'in_review'
  where id = '60000000-0000-4000-8000-000000000001'$$, 0, 'reviewer cannot withdraw approval');
select pg_temp.expect_affected($$delete from public.content_items
  where id = '60000000-0000-4000-8000-000000000001'$$, 0, 'reviewer cannot delete content');
reset role;
select pg_temp.expect_status('60000000-0000-4000-8000-000000000001', 'approved', 'approved item unchanged by reviewer');

-- --- المعتمد أيضًا لا يعدّل المعتمد مباشرة
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_denied($$update public.content_items set ref_key = '9:9'
  where id = '60000000-0000-4000-8000-000000000001'$$, 'approver cannot edit approved content in place');
reset role;

-- --- الاعتماد يشترط قرارًا مسجلًا للمراجعة الحالية
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e1');
insert into public.content_items (id, kind, ref_key, status, revision)
  values ('60000000-0000-4000-8000-000000000002', 'tafsir', '2:1', 'in_review', 50);
select pg_temp.expect_count($$select * from public.content_items
  where id = '60000000-0000-4000-8000-000000000002' and revision = 1$$, 1, 'client cannot choose the revision');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_denied($$update public.content_items set status = 'approved'
  where id = '60000000-0000-4000-8000-000000000002'$$, 'approver cannot approve without a recorded decision');
insert into public.approvals (item_id, decision, item_revision)
  values ('60000000-0000-4000-8000-000000000002', 'approved', 99);
select pg_temp.expect_count($$select * from public.approvals
  where item_id = '60000000-0000-4000-8000-000000000002' and item_revision = 1$$, 1,
  'decision is bound to the current revision by the server');
reset role;

-- المراجع يعدّل المحتوى بعد القرار: يتغير رقم المراجعة فيسقط القرار السابق.
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e1');
update public.content_items set ref_key = '2:2' where id = '60000000-0000-4000-8000-000000000002';
select pg_temp.expect_count($$select * from public.content_items
  where id = '60000000-0000-4000-8000-000000000002' and revision = 2$$, 1, 'editing content bumps the revision');
select pg_temp.expect_affected($$update public.content_items set revision = 1
  where id = '60000000-0000-4000-8000-000000000002' and revision = 2$$, 1, 'revision write is accepted but ignored');
select pg_temp.expect_count($$select * from public.content_items
  where id = '60000000-0000-4000-8000-000000000002' and revision = 2$$, 1, 'revision cannot be rolled back by a client');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_denied($$update public.content_items set status = 'approved'
  where id = '60000000-0000-4000-8000-000000000002'$$, 'a decision on an older revision does not count');
-- آخر قرار هو الحاكم: طلب تعديل بعد موافقة يلغيها.
insert into public.approvals (item_id, decision) values ('60000000-0000-4000-8000-000000000002', 'approved');
insert into public.approvals (item_id, decision, comment)
  values ('60000000-0000-4000-8000-000000000002', 'changes_requested', 'مراجعة العزو');
select pg_temp.expect_denied($$update public.content_items set status = 'approved'
  where id = '60000000-0000-4000-8000-000000000002'$$, 'a later changes_requested overrides an earlier approval');
insert into public.approvals (item_id, decision) values ('60000000-0000-4000-8000-000000000002', 'approved');
update public.content_items set status = 'approved' where id = '60000000-0000-4000-8000-000000000002';
reset role;
select pg_temp.expect_status('60000000-0000-4000-8000-000000000002', 'approved', 'approver approves with a current decision');

-- --- سحب الاعتماد للمعتمد وحده، ويحتاج الاعتماد التالي قرارًا جديدًا
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.content_items set status = 'in_review' where id = '60000000-0000-4000-8000-000000000002';
select pg_temp.expect_count($$select * from public.content_items
  where id = '60000000-0000-4000-8000-000000000002' and status = 'in_review' and revision = 3$$, 1,
  'approver can withdraw approval, which bumps the revision');
select pg_temp.expect_denied($$update public.content_items set status = 'approved'
  where id = '60000000-0000-4000-8000-000000000002'$$, 're-approval needs a new decision');
reset role;

-- --- المراجع لا يعتمد ولا يسجل قرارًا
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e1');
select pg_temp.expect_denied($$update public.content_items set status = 'approved'
  where id = '60000000-0000-4000-8000-000000000002'$$, 'reviewer cannot approve even with decisions on record');
reset role;

-- --- لا تجاوز بصلاحية الخادم (تتجاوز RLS)
select pg_temp.as_service();
select pg_temp.expect_denied($$insert into public.content_items (kind, ref_key, status, created_by)
  values ('tafsir', '3:1', 'approved', '00000000-0000-4000-8000-0000000000e1')$$,
  'service role cannot insert approved content');
select pg_temp.expect_denied($$update public.content_items set status = 'approved'
  where id = '60000000-0000-4000-8000-000000000002'$$, 'service role cannot approve without an approver');
select pg_temp.expect_denied($$update public.content_items set ref_key = '9:9'
  where id = '60000000-0000-4000-8000-000000000001'$$, 'service role cannot edit approved content');
select pg_temp.expect_denied($$update public.content_items set status = 'draft'
  where id = '60000000-0000-4000-8000-000000000001'$$, 'service role cannot withdraw approval');
select pg_temp.expect_denied($$delete from public.content_items
  where id = '60000000-0000-4000-8000-000000000001'$$, 'service role cannot delete content');
select pg_temp.expect_denied($$insert into public.approvals (item_id, reviewer_id, decision)
  values ('60000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-0000000000e1', 'approved')$$,
  'service role cannot record a decision for a non-approver');
select pg_temp.expect_denied($$update public.approvals set decision = 'rejected'$$, 'approvals cannot be edited');
select pg_temp.expect_denied($$delete from public.approvals$$, 'approvals cannot be deleted');
select pg_temp.expect_denied($$truncate public.approvals$$, 'approvals cannot be truncated');
select pg_temp.expect_denied($$truncate public.content_items cascade$$, 'content cannot be truncated');
select pg_temp.expect_denied($$truncate public.user_roles$$, 'roles cannot be truncated');
select pg_temp.expect_count('select * from public.approvals', 5, 'all decisions kept');

-- --- صلاحيات العميل الخطرة مسحوبة
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_denied($$truncate public.bookmarks$$, 'client cannot truncate (bypassing RLS)');
select pg_temp.expect_denied($$create trigger x before insert on public.notes
  for each row execute function public.forbid_truncate()$$, 'client cannot create triggers');
select pg_temp.expect_affected($$update public.approvals set comment = 'x'$$, 0, 'approver cannot edit decisions');
reset role;

-- ================================================ منح الأدوار
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e1');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values (auth.uid(), 'sharia_approver', auth.uid())$$, 'reviewer cannot grant self sharia_approver');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values ('00000000-0000-4000-8000-00000000000a', 'sharia_reviewer', auth.uid())$$, 'reviewer cannot grant roles to others');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values ('00000000-0000-4000-8000-00000000000a', 'sharia_approver', auth.uid())$$, 'approver cannot grant sharia_approver');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-0000000000ad');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values (auth.uid(), 'sharia_approver', auth.uid())$$, 'tech_admin cannot grant self sharia_approver');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values (auth.uid(), 'teacher', auth.uid())$$, 'tech_admin cannot grant self any role');
select pg_temp.expect_affected($$update public.user_roles set role = 'sharia_approver'
  where user_id = auth.uid()$$, 0, 'tech_admin cannot rewrite own role');
reset role;

-- حتى لو أخطأت سياسة RLS لاحقًا: المشغّل يمنع طلبات المستخدمين مباشرة.
select pg_temp.as_owner();
alter table public.user_roles disable row level security;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000ad');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values (auth.uid(), 'sharia_approver', auth.uid())$$, 'trigger blocks self-grant even without RLS');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role, granted_by)
  values ('00000000-0000-4000-8000-00000000000a', 'sharia_approver', auth.uid())$$,
  'trigger blocks app users granting sharia roles even without RLS');
select pg_temp.expect_denied($$delete from public.user_roles where role = 'sharia_approver'$$,
  'trigger blocks app users revoking sharia roles even without RLS');
select pg_temp.as_owner();
alter table public.user_roles enable row level security;

-- ============================= المسار الإداري الموثوق وفصل المهام
select pg_temp.as_service();
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role)
  values ('00000000-0000-4000-8000-00000000000b', 'sharia_reviewer')$$, 'service_role cannot grant a sharia role directly');
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role)
  values ('00000000-0000-4000-8000-00000000000b', 'tech_admin')$$, 'service_role cannot grant tech_admin directly');
select pg_temp.expect_denied($$delete from public.user_roles where role = 'sharia_approver'$$,
  'service_role cannot revoke a sharia role directly');
select pg_temp.expect_denied($$select private.admin_grant_role('00000000-0000-4000-8000-00000000000b', 'sharia_reviewer', 'محاولة من الخادم')$$,
  'service_role cannot reach the trusted admin path');
select pg_temp.expect_denied($$insert into private.trusted_actions (action, target_user, role, justification)
  values ('grant_role', '00000000-0000-4000-8000-00000000000b', 'sharia_reviewer', 'تزوير سجل موثوق')$$,
  'service_role cannot forge a trusted action');
select pg_temp.expect_denied($$select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-0000000000e2', true);
  insert into public.approvals (item_id, reviewer_id, decision)
  values ('60000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-0000000000e2', 'approved')$$,
  'service_role impersonating the approver is still blocked (no authenticated role grant)');
reset role;

-- service_role بلا هوية: لا يسجل قرارًا باسم معتمد حقيقي.
select pg_temp.as_service();
select pg_temp.expect_denied($$insert into public.approvals (item_id, reviewer_id, decision)
  values ('60000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-0000000000e2', 'approved')$$,
  'service_role cannot record a decision on behalf of a real approver');
reset role;

select pg_temp.as_owner();
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role)
  values ('00000000-0000-4000-8000-00000000000b', 'sharia_reviewer')$$, 'even the owner needs the trusted path for privileged roles');
select pg_temp.expect_denied($$select private.admin_grant_role('00000000-0000-4000-8000-00000000000b', 'sharia_reviewer', 'قصير')$$,
  'the trusted path requires a real justification');
select pg_temp.expect_denied($$select private.admin_grant_role('00000000-0000-4000-8000-0000000000ad', 'sharia_approver', 'محاولة جمع دورين متعارضين')$$,
  'tech_admin cannot also be sharia_approver (trusted path)');
select pg_temp.expect_denied($$select private.admin_grant_role('00000000-0000-4000-8000-0000000000e2', 'tech_admin', 'محاولة جمع دورين متعارضين')$$,
  'sharia_approver cannot also be tech_admin (trusted path)');
select pg_temp.expect_denied($$update public.user_roles set role = 'tech_admin'
  where user_id = '00000000-0000-4000-8000-0000000000e1'$$, 'roles are not edited in place');
select private.admin_grant_role('00000000-0000-4000-8000-0000000000e1', 'sharia_approver', 'ترقية المراجع إلى معتمد بقرار اللجنة');
select pg_temp.expect_count($$select * from public.user_roles
  where user_id = '00000000-0000-4000-8000-0000000000e1' and role = 'sharia_approver'$$, 1,
  'trusted path grants a sharia role');
select pg_temp.expect_count($$select * from private.trusted_actions
  where target_user = '00000000-0000-4000-8000-0000000000e1' and role = 'sharia_approver'
    and performed_by = session_user and justification like 'ترقية%'$$, 1,
  'trusted grant is logged with who and why');
select pg_temp.expect_denied($$update private.trusted_actions set justification = 'تغيير السجل الإداري'$$,
  'trusted action log is append-only');
select pg_temp.expect_denied($$delete from private.trusted_actions$$, 'trusted action log cannot be deleted');
-- قيد فصل المهام لا يُتجاوز حتى بتعطيل المشغّل التفسيري.
alter table public.user_roles disable trigger user_roles_guard;
select pg_temp.expect_denied($$insert into public.user_roles (user_id, role)
  values ('00000000-0000-4000-8000-0000000000ad', 'sharia_reviewer')$$,
  'separation holds as a constraint even without the guard trigger');
alter table public.user_roles enable trigger user_roles_guard;

-- منح متزامن: معاملتان تمنحان tech_admin وsharia_approver للمستخدم نفسه.
create extension if not exists dblink;
insert into auth.users values ('00000000-0000-4000-8000-0000000000c1');
select set_config('athar.test_conn', :'conn', false);
do $$
declare
  conn text := current_setting('athar.test_conn');
  waited int := 0;
  err text;
begin
  perform dblink_connect('c1', conn);
  perform dblink_connect('c2', conn);
  perform dblink_exec('c1', 'begin');
  perform * from dblink('c1', $q$select private.admin_grant_role('00000000-0000-4000-8000-0000000000c1', 'tech_admin', 'اختبار المنح المتزامن الأول')::text$q$) as t(r text);
  perform dblink_exec('c2', 'begin');
  perform dblink_send_query('c2', $q$select private.admin_grant_role('00000000-0000-4000-8000-0000000000c1', 'sharia_approver', 'اختبار المنح المتزامن الثاني')::text$q$);
  -- ننتظر حتى تُحجب المعاملة الثانية على قفل الصف نفسه.
  loop
    exit when exists (select 1 from pg_stat_activity
      where wait_event_type = 'Lock' and query like '%اختبار المنح المتزامن الثاني%');
    waited := waited + 1;
    if waited > 100 then raise exception 'FAIL: second grant never blocked'; end if;
    perform pg_sleep(0.05);
  end loop;
  perform dblink_exec('c1', 'commit');
  -- النتيجة تحمل خطأ المعاملة الثانية؛ قطع الاتصال يتراجع عنها.
  perform * from dblink_get_result('c2', false) as t(r text);
  err := coalesce(dblink_error_message('c2'), 'no error');
  perform dblink_disconnect('c2');
  perform dblink_disconnect('c1');
  if err not like '%tech_admin_never_with_sharia%' then
    raise exception 'FAIL: concurrent grant not rejected by the separation constraint: %', err;
  end if;
  raise notice 'ok: concurrent tech_admin + sharia grants are rejected';
end $$;
select pg_temp.expect_count($$select * from public.user_roles
  where user_id = '00000000-0000-4000-8000-0000000000c1'$$, 1, 'only the first concurrent grant survives');

-- ===================== لا قرار جديد لمحتوى معتمد قبل سحبه رسميًا
-- العنصر 1 معتمد.
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_denied($$insert into public.approvals (item_id, decision)
  values ('60000000-0000-4000-8000-000000000001', 'changes_requested')$$,
  'no new decision on approved content');
reset role;
select pg_temp.as_owner();
select pg_temp.expect_denied($$select private.admin_record_decision('60000000-0000-4000-8000-000000000001',
  '00000000-0000-4000-8000-0000000000e2', 'rejected', null, 'محاولة قرار على محتوى معتمد')$$,
  'not even the trusted path adds a decision to approved content');
-- المسار الموثوق يسجل قرارًا باسم معتمد حقيقي فقط، ويُوثَّق.
select pg_temp.expect_denied($$select private.admin_record_decision('60000000-0000-4000-8000-000000000002',
  '00000000-0000-4000-8000-00000000000a', 'approved', null, 'قرار باسم غير معتمد')$$,
  'trusted path cannot sign for a non-approver');
select private.admin_record_decision('60000000-0000-4000-8000-000000000002',
  '00000000-0000-4000-8000-0000000000e2', 'changes_requested', 'قرار اللجنة في الاجتماع',
  'تسجيل قرار اللجنة المكتوب نيابة عن المعتمد');
select pg_temp.expect_count($$select * from private.trusted_actions
  where action = 'record_decision' and item_id = '60000000-0000-4000-8000-000000000002'$$, 1,
  'trusted decision is logged');
reset role;

-- بعد السحب الرسمي (العنصر 2 قيد المراجعة): قرار جديد ثم اعتماد، ثم يُقفل.
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
insert into public.approvals (item_id, decision) values ('60000000-0000-4000-8000-000000000002', 'approved');
update public.content_items set status = 'approved' where id = '60000000-0000-4000-8000-000000000002';
select pg_temp.expect_denied($$insert into public.approvals (item_id, decision)
  values ('60000000-0000-4000-8000-000000000002', 'rejected')$$,
  'approval locks the decision log until withdrawn');
update public.content_items set status = 'in_review' where id = '60000000-0000-4000-8000-000000000002';
insert into public.approvals (item_id, decision, comment)
  values ('60000000-0000-4000-8000-000000000002', 'changes_requested', 'بعد السحب');
reset role;
select pg_temp.expect_count($$select * from public.approvals
  where item_id = '60000000-0000-4000-8000-000000000002' and comment = 'بعد السحب'$$, 1,
  'decisions resume after a formal withdrawal');

-- ================================== شجرة الأسانيد ومداراتها (بيانات محايدة)
-- المستخدم A يكتب، وB مستخدم آخر، وe2 المعتمد الشرعي.
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
insert into public.scholarly_sources (id, created_at, updated_at, title, search_text)
  values ('70000000-0000-4000-8000-000000000001', now(), now(), 'مصدر اختبار', 'مصدر اختبار');
insert into public.narrators (id, created_at, updated_at, name, search_name)
  values ('71000000-0000-4000-8000-000000000001', now(), now(), 'راوي اختبار', 'راوي اختبار');
insert into public.hadiths (id, created_at, updated_at, title, matn, search_matn) values
  ('72000000-0000-4000-8000-000000000001', now(), now(), 'حديث اختبار', 'نص اختبار', 'نص اختبار'),
  ('72000000-0000-4000-8000-000000000002', now(), now(), 'حديث اختبار 2', 'نص اختبار', 'نص اختبار');
insert into public.isnads (id, created_at, updated_at, hadith_id, source_id, raw_text, chain)
  values ('73000000-0000-4000-8000-000000000001', now(), now(), '72000000-0000-4000-8000-000000000001',
          '70000000-0000-4000-8000-000000000001', 'نص إسناد اختبار',
          '[{"name": "راوي اختبار", "narratorId": "71000000-0000-4000-8000-000000000001"}]');
select pg_temp.expect_denied($$insert into public.isnads (id, created_at, updated_at, hadith_id, source_id, raw_text, chain, status)
  values ('73000000-0000-4000-8000-000000000009', now(), now(), '72000000-0000-4000-8000-000000000001',
          '70000000-0000-4000-8000-000000000001', 'x', '[{"name": "x"}]', 'approved')$$,
  'isnad: no record is born approved');
select pg_temp.expect_denied($$insert into public.hadiths (id, owner_id, created_at, updated_at, title, matn, search_matn)
  values ('72000000-0000-4000-8000-000000000009', '00000000-0000-4000-8000-00000000000b', now(), now(), 't', 'm', 'm')$$,
  'isnad: no writing in another user''s name');
select pg_temp.expect_denied($$insert into public.isnads (id, created_at, updated_at, hadith_id, source_id, raw_text, chain)
  values ('73000000-0000-4000-8000-000000000008', now(), now(), '72000000-0000-4000-8000-000000000001',
          '70000000-0000-4000-8000-000000000001', 'x', '[]')$$, 'isnad: empty chain rejected');
select pg_temp.expect_denied($$insert into public.narrators (id, created_at, updated_at, name, search_name, bio)
  values ('71000000-0000-4000-8000-000000000009', now(), now(), 'راوي', 'راوي', 'ترجمة بلا مصدر')$$,
  'isnad: a biography needs its source');
select pg_temp.expect_denied($$update public.isnads set status = 'approved'
  where id = '73000000-0000-4000-8000-000000000001'$$, 'isnad: author cannot approve');
select pg_temp.expect_affected($$delete from public.isnads$$, 0, 'isnad: no hard delete (no policy)');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count('select * from public.isnads', 0, 'isnad: drafts are private to their author');
select pg_temp.expect_affected($$update public.isnads set raw_text = 'تغيير'$$, 0, 'isnad: others cannot edit');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_count('select * from public.isnads', 0, 'isnad: reviewers do not see drafts');
reset role;

-- إرسال للمراجعة ثم قرار المعتمد.
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
update public.isnads set status = 'in_review' where id = '73000000-0000-4000-8000-000000000001';
update public.hadiths set status = 'in_review';
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_count('select * from public.isnads', 1, 'isnad: approver sees records in review');
select pg_temp.expect_denied($$update public.isnads set status = 'approved', raw_text = 'تغيير'
  where id = '73000000-0000-4000-8000-000000000001'$$, 'isnad: a decision does not change the record');
select pg_temp.expect_denied($$update public.hadiths set status = 'approved'
  where id = '72000000-0000-4000-8000-000000000001'$$, 'isnad: a hadith needs an approved route first');
update public.isnads set status = 'approved' where id = '73000000-0000-4000-8000-000000000001';
update public.hadiths set status = 'approved' where id = '72000000-0000-4000-8000-000000000001';
select pg_temp.expect_denied($$update public.hadiths set status = 'approved'
  where id = '72000000-0000-4000-8000-000000000002'$$, 'isnad: no approval without a route');
select pg_temp.expect_count($$select * from public.scholarly_revisions
  where row_id = '73000000-0000-4000-8000-000000000001' and action = 'approve'
    and owner_id = '00000000-0000-4000-8000-0000000000e2'
    and source_id = '70000000-0000-4000-8000-000000000001'$$, 1, 'isnad: the decision is logged with approver and source');
-- لا يعتمد ما كتبه بنفسه.
insert into public.scholarly_sources (id, created_at, updated_at, title, search_text, status)
  values ('70000000-0000-4000-8000-000000000002', now(), now(), 'مصدر المعتمد', 'x', 'in_review');
select pg_temp.expect_denied($$update public.scholarly_sources set status = 'approved'
  where id = '70000000-0000-4000-8000-000000000002'$$, 'isnad: an approver does not approve their own record');
reset role;

select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count('select * from public.isnads', 1, 'isnad: approved routes are readable by all users');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_denied($$update public.isnads set raw_text = 'تغيير'
  where id = '73000000-0000-4000-8000-000000000001'$$, 'isnad: approved records are locked');
select pg_temp.expect_denied($$update public.isnads set status = 'draft'
  where id = '73000000-0000-4000-8000-000000000001'$$, 'isnad: the author cannot withdraw approval');
select pg_temp.expect_affected($$update public.scholarly_revisions set note = 'x'$$, 0, 'isnad: revisions cannot be edited by app users');
select pg_temp.expect_denied($$insert into public.scholarly_revisions (id, owner_id, created_at, updated_at, entity, row_id, action)
  values (gen_random_uuid(), '00000000-0000-4000-8000-0000000000e2', now(), now(), 'isnads',
          '73000000-0000-4000-8000-000000000001', 'approve')$$, 'isnad: no forged decision in the log');
reset role;

-- service_role لا يعتمد ولا يحذف.
select pg_temp.as_service();
select pg_temp.expect_denied($$update public.hadiths set status = 'approved'
  where id = '72000000-0000-4000-8000-000000000002'$$, 'isnad: service_role cannot approve');
select pg_temp.expect_denied($$delete from public.hadiths$$, 'isnad: service_role cannot delete');
select pg_temp.expect_denied($$truncate public.isnads cascade$$, 'isnad: no truncate');
select pg_temp.expect_denied($$update public.scholarly_revisions set note = 'x'$$, 'isnad: revisions are append-only even for service_role');
select pg_temp.expect_denied($$delete from public.scholarly_revisions$$, 'isnad: revisions cannot be deleted');
reset role;

-- السحب الرسمي ثم التعديل يعيده مسودة.
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.isnads set status = 'in_review' where id = '73000000-0000-4000-8000-000000000001';
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
update public.isnads set page = '12' where id = '73000000-0000-4000-8000-000000000001';
reset role;
select pg_temp.as_owner();
select pg_temp.expect_count($$select * from public.isnads
  where id = '73000000-0000-4000-8000-000000000001' and status = 'draft' and page = '12'$$, 1,
  'isnad: after withdrawal an edit returns the record to draft');
select pg_temp.expect_count($$select * from public.scholarly_revisions
  where row_id = '73000000-0000-4000-8000-000000000001' and action = 'withdraw'$$, 1, 'isnad: withdrawal is logged');


-- ================================== دعم المزامنة (20270101000000_sync_support)
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
insert into public.notes (id, created_at, updated_at, ref_type, ref_key, body, server_updated_at)
  values ('74000000-0000-4000-8000-000000000001', '2020-01-01', '2020-01-01', 'ayah', '1:1', 'ملاحظة',
          '1999-01-01');
select pg_temp.expect_count($$select * from public.notes where id = '74000000-0000-4000-8000-000000000001'
  and server_updated_at > now() - interval '1 hour'$$, 1,
  'sync: the server sets server_updated_at, ignoring the client value and old device clocks');
create temp table t_stamp as select server_updated_at as s from public.notes
  where id = '74000000-0000-4000-8000-000000000001';
update public.notes set body = 'ملاحظة 2', server_updated_at = '1999-01-01'
  where id = '74000000-0000-4000-8000-000000000001';
select pg_temp.expect_count($$select * from public.notes n, t_stamp
  where n.id = '74000000-0000-4000-8000-000000000001' and n.server_updated_at > t_stamp.s$$, 1,
  'sync: every update advances server_updated_at');
reset role;

-- قرار المعتمد يحرّك المؤشر وإن لم يتغير updated_at.
select pg_temp.as_owner();
create temp table t_hadith as select server_updated_at as s from public.hadiths
  where id = '72000000-0000-4000-8000-000000000002';
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
insert into public.isnads (id, created_at, updated_at, hadith_id, source_id, raw_text, chain, status)
  values ('73000000-0000-4000-8000-000000000003', now(), now(), '72000000-0000-4000-8000-000000000002',
          '70000000-0000-4000-8000-000000000001', 'نص إسناد اختبار 3', '[{"name": "راوي اختبار"}]', 'in_review');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.isnads set status = 'approved' where id = '73000000-0000-4000-8000-000000000003';
update public.hadiths set status = 'approved' where id = '72000000-0000-4000-8000-000000000002';
reset role;
select pg_temp.as_owner();
select pg_temp.expect_count($$select * from public.hadiths h, t_hadith
  where h.id = '72000000-0000-4000-8000-000000000002' and h.status = 'approved' and h.server_updated_at > t_hadith.s$$, 1,
  'sync: an approval decision advances server_updated_at, so other devices pull it');
reset role;

-- سحب الاعتماد يصل لغير صاحبه بالمعرّف والحالة فقط.
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count($$select * from public.scholarly_withdrawn('2000-01-01')
  where entity = 'isnads' and id = '73000000-0000-4000-8000-000000000001' and status = 'draft'$$, 1,
  'sync: a withdrawn approval is reported to other users');
select pg_temp.expect_count($$select * from public.scholarly_withdrawn('2000-01-01')
  where id in ('72000000-0000-4000-8000-000000000001', '73000000-0000-4000-8000-000000000003')$$, 0,
  'sync: approved records are not reported as withdrawn');
select pg_temp.expect_count($$select * from public.scholarly_withdrawn('2000-01-01')
  where entity = 'scholarly_sources' and id = '70000000-0000-4000-8000-000000000002'$$, 0,
  'sync: a record never approved is not revealed');
select pg_temp.expect_count($$select * from public.scholarly_withdrawn(now() + interval '1 day')$$, 0,
  'sync: the since cursor limits the result');
reset role;
set role anon;
select pg_temp.expect_denied($$select * from public.scholarly_withdrawn('2000-01-01')$$,
  'sync: anon cannot call scholarly_withdrawn');
reset role;


-- ================================== أقوال النقاد وروابط الشيوخ (20270101010000)
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_denied($$insert into public.critic_statements (id, created_at, updated_at, narrator_id, critic, statement)
  values ('76000000-0000-4000-8000-000000000009', now(), now(), '71000000-0000-4000-8000-000000000001', 'ناقد اختبار', 'قول اختبار')$$,
  'critics: a statement needs its source');
select pg_temp.expect_denied($$insert into public.critic_statements (id, created_at, updated_at, narrator_id, isnad_id, critic, statement, source_id)
  values ('76000000-0000-4000-8000-000000000008', now(), now(), '71000000-0000-4000-8000-000000000001',
          '73000000-0000-4000-8000-000000000001', 'ناقد اختبار', 'قول اختبار', '70000000-0000-4000-8000-000000000001')$$,
  'critics: a statement is about one narrator or one route');
insert into public.critic_statements (id, created_at, updated_at, narrator_id, critic, statement, source_id, page, status)
  values ('76000000-0000-4000-8000-000000000001', now(), now(), '71000000-0000-4000-8000-000000000001',
          'ناقد اختبار', 'قول اختبار', '70000000-0000-4000-8000-000000000001', '9', 'in_review');
select pg_temp.expect_denied($$insert into public.narrator_links (id, created_at, updated_at, shaykh_id, student_id, source_id)
  values ('77000000-0000-4000-8000-000000000009', now(), now(), '71000000-0000-4000-8000-000000000001',
          '71000000-0000-4000-8000-000000000001', '70000000-0000-4000-8000-000000000001')$$,
  'links: a narrator is not their own shaykh');
select pg_temp.expect_denied($$update public.critic_statements set status = 'approved'
  where id = '76000000-0000-4000-8000-000000000001'$$, 'critics: the author cannot approve');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count('select * from public.critic_statements', 0, 'critics: statements in review are private');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.critic_statements set status = 'approved' where id = '76000000-0000-4000-8000-000000000001';
select pg_temp.expect_count($$select * from public.scholarly_revisions
  where entity = 'critic_statements' and row_id = '76000000-0000-4000-8000-000000000001' and action = 'approve'
    and source_id = '70000000-0000-4000-8000-000000000001'$$, 1, 'critics: the approval is logged with its source');
select pg_temp.expect_count($$select * from public.scholarly_revisions
  where row_id = '73000000-0000-4000-8000-000000000003' and action = 'approve'
    and source_id = '70000000-0000-4000-8000-000000000001'$$, 1, 'critics: earlier tables still log their source');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count('select * from public.critic_statements', 1, 'critics: approved statements are readable by all users');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_denied($$update public.critic_statements set statement = 'تغيير'
  where id = '76000000-0000-4000-8000-000000000001'$$, 'critics: approved statements are locked');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.critic_statements set status = 'in_review' where id = '76000000-0000-4000-8000-000000000001';
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count($$select * from public.scholarly_withdrawn('2000-01-01')
  where entity = 'critic_statements' and id = '76000000-0000-4000-8000-000000000001'$$, 1,
  'critics: a withdrawn statement is reported to other devices');
reset role;
select pg_temp.as_service();
select pg_temp.expect_denied($$delete from public.critic_statements$$, 'critics: no hard delete, even for service_role');
reset role;

-- ================================== آية وحديث متعلق بها (20270102000000)
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_denied($$insert into public.ayah_hadith_links (id, created_at, updated_at, ayah_key, hadith_id)
  values ('78000000-0000-4000-8000-000000000009', now(), now(), '2:255', '72000000-0000-4000-8000-000000000002')$$,
  'ayah links: a link needs its source');
select pg_temp.expect_denied($$insert into public.ayah_hadith_links (id, created_at, updated_at, ayah_key, hadith_id, source_id)
  values ('78000000-0000-4000-8000-000000000008', now(), now(), 'two:255', '72000000-0000-4000-8000-000000000002',
          '70000000-0000-4000-8000-000000000001')$$,
  'ayah links: the ayah key is surah:ayah');
select pg_temp.expect_denied($$insert into public.ayah_hadith_links (id, created_at, updated_at, ayah_key, hadith_id, source_id)
  values ('78000000-0000-4000-8000-000000000006', now(), now(), '1:8', '72000000-0000-4000-8000-000000000002',
          '70000000-0000-4000-8000-000000000001')$$,
  'ayah links: al-Fatiha has 7 ayahs, so 1:8 is refused');
select pg_temp.expect_denied($$insert into public.ayah_hadith_links (id, created_at, updated_at, ayah_key, hadith_id, source_id)
  values ('78000000-0000-4000-8000-000000000005', now(), now(), '02:255', '72000000-0000-4000-8000-000000000002',
          '70000000-0000-4000-8000-000000000001')$$,
  'ayah links: no leading zeros, one form per ayah');
select pg_temp.expect_count($$select 1 where public.is_valid_ayah_key('114:6') and public.is_valid_ayah_key('2:286')
  and not public.is_valid_ayah_key('115:1') and not public.is_valid_ayah_key('2:287')$$, 1,
  'ayah links: surah and ayah ranges follow the mushaf counts');
select pg_temp.expect_denied($$insert into public.ayah_hadith_links (id, created_at, updated_at, ayah_key, hadith_id, source_id, status)
  values ('78000000-0000-4000-8000-000000000007', now(), now(), '2:255', '72000000-0000-4000-8000-000000000002',
          '70000000-0000-4000-8000-000000000001', 'approved')$$,
  'ayah links: a new link cannot start approved');
insert into public.ayah_hadith_links (id, created_at, updated_at, ayah_key, hadith_id, source_id, page, status)
  values ('78000000-0000-4000-8000-000000000001', now(), now(), '2:255', '72000000-0000-4000-8000-000000000002',
          '70000000-0000-4000-8000-000000000001', '4', 'in_review');
select pg_temp.expect_denied($$update public.ayah_hadith_links set status = 'approved'
  where id = '78000000-0000-4000-8000-000000000001'$$, 'ayah links: the author cannot approve');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count('select * from public.ayah_hadith_links', 0, 'ayah links: links in review are private');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.ayah_hadith_links set status = 'approved' where id = '78000000-0000-4000-8000-000000000001';
select pg_temp.expect_count($$select * from public.scholarly_revisions
  where entity = 'ayah_hadith_links' and row_id = '78000000-0000-4000-8000-000000000001' and action = 'approve'
    and source_id = '70000000-0000-4000-8000-000000000001'$$, 1, 'ayah links: the approval is logged with its source');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count($$select * from public.ayah_hadith_links where ayah_key = '2:255'$$, 1,
  'ayah links: approved links are readable by all users');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_denied($$update public.ayah_hadith_links set ayah_key = '2:256'
  where id = '78000000-0000-4000-8000-000000000001'$$, 'ayah links: approved links are locked');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.ayah_hadith_links set status = 'in_review' where id = '78000000-0000-4000-8000-000000000001';
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count($$select * from public.scholarly_withdrawn('2000-01-01')
  where entity = 'ayah_hadith_links' and id = '78000000-0000-4000-8000-000000000001'$$, 1,
  'ayah links: a withdrawn link is reported to other devices');
reset role;
set role anon;
select pg_temp.expect_denied($$select * from public.ayah_hadith_links$$, 'ayah links: anon cannot read');
reset role;
select pg_temp.as_service();
select pg_temp.expect_denied($$delete from public.ayah_hadith_links$$, 'ayah links: no hard delete, even for service_role');
reset role;

-- ================================== موسوعة المسائل الفقهية (20270103000000)
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
insert into public.fiqh_issues (id, created_at, updated_at, title, chapter, search_text, status)
  values ('79000000-0000-4000-8000-000000000001', now(), now(), 'مسألة اختبار', 'taharah', 'مسالة اختبار', 'in_review');
select pg_temp.expect_denied($$insert into public.fiqh_positions (id, created_at, updated_at, issue_id, school, position, quoted_text, search_text)
  values ('79100000-0000-4000-8000-000000000009', now(), now(), '79000000-0000-4000-8000-000000000001', 'hanafi', 'قول اختبار', 'نص اختبار', 'قول')$$,
  'fiqh: a position needs its source');
select pg_temp.expect_denied($$insert into public.fiqh_positions (id, created_at, updated_at, issue_id, position, quoted_text, source_id, search_text)
  values ('79100000-0000-4000-8000-000000000008', now(), now(), '79000000-0000-4000-8000-000000000001', 'قول اختبار', 'نص اختبار', '70000000-0000-4000-8000-000000000001', 'قول')$$,
  'fiqh: a position names its school or scholar');
select pg_temp.expect_denied($$insert into public.fiqh_positions (id, created_at, updated_at, issue_id, school, position, quoted_text, source_id, search_text)
  values ('79100000-0000-4000-8000-000000000007', now(), now(), '79000000-0000-4000-8000-000000000001', 'Hanafi School', 'قول اختبار', 'نص اختبار', '70000000-0000-4000-8000-000000000001', 'قول')$$,
  'fiqh: a school is a lowercase key');
insert into public.fiqh_positions (id, created_at, updated_at, issue_id, school, position, quoted_text, internal_note, source_id, page, search_text, status)
  values ('79100000-0000-4000-8000-000000000001', now(), now(), '79000000-0000-4000-8000-000000000001', 'hanafi', 'قول اختبار', 'نص اختبار', 'رواية اختبار', '70000000-0000-4000-8000-000000000001', '3', 'قول', 'in_review');
-- قولان للمذهب نفسه: لا يُفترض اتفاق المذهب.
insert into public.fiqh_positions (id, created_at, updated_at, issue_id, school, position, quoted_text, source_id, search_text)
  values ('79100000-0000-4000-8000-000000000002', now(), now(), '79000000-0000-4000-8000-000000000001', 'hanafi', 'قول ثان', 'نص ثان', '70000000-0000-4000-8000-000000000001', 'قول');
select pg_temp.expect_count($$select * from public.fiqh_positions where issue_id = '79000000-0000-4000-8000-000000000001' and school = 'hanafi'$$, 2,
  'fiqh: one school can hold several positions');
select pg_temp.expect_denied($$insert into public.fiqh_evidences (id, created_at, updated_at, issue_id, kind, evidence_text, source_id)
  values ('79200000-0000-4000-8000-000000000009', now(), now(), '79000000-0000-4000-8000-000000000001', 'quran', 'دليل اختبار', '70000000-0000-4000-8000-000000000001')$$,
  'fiqh: quran evidence names its ayah');
select pg_temp.expect_denied($$insert into public.fiqh_evidences (id, created_at, updated_at, issue_id, kind, ayah_key, evidence_text, source_id)
  values ('79200000-0000-4000-8000-000000000008', now(), now(), '79000000-0000-4000-8000-000000000001', 'quran', '1:8', 'دليل اختبار', '70000000-0000-4000-8000-000000000001')$$,
  'fiqh: the ayah must exist');
select pg_temp.expect_denied($$insert into public.fiqh_evidences (id, created_at, updated_at, issue_id, kind, evidence_text, source_id)
  values ('79200000-0000-4000-8000-000000000007', now(), now(), '79000000-0000-4000-8000-000000000001', 'hadith', 'دليل اختبار', '70000000-0000-4000-8000-000000000001')$$,
  'fiqh: hadith evidence names its hadith');
select pg_temp.expect_denied($$insert into public.fiqh_evidences (id, created_at, updated_at, issue_id, kind, evidence_text)
  values ('79200000-0000-4000-8000-000000000006', now(), now(), '79000000-0000-4000-8000-000000000001', 'ijma', 'دليل اختبار')$$,
  'fiqh: evidence needs its source');
insert into public.fiqh_evidences (id, created_at, updated_at, issue_id, position_id, kind, hadith_id, evidence_text, source_id, istidlal, status)
  values ('79200000-0000-4000-8000-000000000001', now(), now(), '79000000-0000-4000-8000-000000000001', '79100000-0000-4000-8000-000000000001', 'hadith', '72000000-0000-4000-8000-000000000002', 'دليل اختبار', '70000000-0000-4000-8000-000000000001', 'وجه اختبار', 'in_review');
select pg_temp.expect_denied($$insert into public.fiqh_editorial_notes (id, created_at, updated_at, issue_id, kind, body, status)
  values ('79300000-0000-4000-8000-000000000009', now(), now(), '79000000-0000-4000-8000-000000000001', 'tarjih', 'ترجيح اختبار', 'approved')$$,
  'fiqh: a tarjih cannot start approved');
select pg_temp.expect_denied($$update public.fiqh_positions set status = 'approved' where id = '79100000-0000-4000-8000-000000000001'$$,
  'fiqh: the author cannot approve');
insert into public.favorites (id, created_at, updated_at, ref_type, ref_key)
  values ('79400000-0000-4000-8000-000000000001', now(), now(), 'fiqh_issue', '79000000-0000-4000-8000-000000000001');
select pg_temp.expect_count($$select * from public.favorites where ref_type = 'fiqh_issue'$$, 1,
  'fiqh: issues can be saved to favorites');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count('select * from public.fiqh_positions', 0, 'fiqh: positions in review are private');
select pg_temp.expect_count('select * from public.fiqh_revisions', 0, 'fiqh: others see no revisions of private drafts');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.fiqh_positions set status = 'approved' where id = '79100000-0000-4000-8000-000000000001';
select pg_temp.expect_count($$select * from public.fiqh_revisions
  where entity = 'fiqh_positions' and row_id = '79100000-0000-4000-8000-000000000001' and action = 'approve' and source_id = '70000000-0000-4000-8000-000000000001'$$, 1,
  'fiqh: the approval is logged with its source in fiqh_revisions');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count($$select * from public.fiqh_positions where id = '79100000-0000-4000-8000-000000000001'$$, 1,
  'fiqh: approved positions are readable by all users');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_denied($$update public.fiqh_positions set quoted_text = 'تغيير' where id = '79100000-0000-4000-8000-000000000001'$$,
  'fiqh: approved positions are locked');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
update public.fiqh_positions set status = 'in_review' where id = '79100000-0000-4000-8000-000000000001';
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000b');
select pg_temp.expect_count($$select * from public.scholarly_withdrawn('2000-01-01')
  where entity = 'fiqh_positions' and id = '79100000-0000-4000-8000-000000000001'$$, 1, 'fiqh: a withdrawn position is reported to other devices');
reset role;
-- قائمة المراجعة في التطبيق: الاستعلام والقرار نفسيهما (review_gateway.dart).
-- مراجع بلا اعتماد (e1 رُقّي إلى معتمد في قسم سابق).
insert into auth.users values ('00000000-0000-4000-8000-0000000000e3');
select private.admin_grant_role('00000000-0000-4000-8000-0000000000e3', 'sharia_reviewer', 'مراجع لاختبار قائمة المراجعة');
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e3');
select pg_temp.expect_count($$select * from public.fiqh_positions
  where status = 'in_review' and deleted_at is null and owner_id <> auth.uid()$$, 1,
  'review queue: a reviewer sees what is in review');
select pg_temp.expect_affected($$update public.fiqh_positions set status = 'approved'
  where id = '79100000-0000-4000-8000-000000000001' and status = 'in_review'$$, 0,
  'review queue: a reviewer cannot decide');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-00000000000a');
select pg_temp.expect_count($$select * from public.fiqh_positions
  where status = 'in_review' and deleted_at is null and owner_id <> auth.uid()$$, 0,
  'review queue: an author without a role sees nothing of others in review');
reset role;
select pg_temp.as_user('00000000-0000-4000-8000-0000000000e2');
select pg_temp.expect_affected($$update public.fiqh_evidences set status = 'rejected'
  where id = '79200000-0000-4000-8000-000000000001' and status = 'in_review'$$, 1,
  'review queue: an approver rejects what is in review');
select pg_temp.expect_count($$select * from public.fiqh_revisions
  where entity = 'fiqh_evidences' and row_id = '79200000-0000-4000-8000-000000000001' and action = 'reject'$$, 1,
  'review queue: the rejection is logged');
select pg_temp.expect_affected($$update public.fiqh_evidences set status = 'approved'
  where id = '79200000-0000-4000-8000-000000000001' and status = 'in_review'$$, 0,
  'review queue: a decided record is no longer in the queue');
reset role;
set role anon;
select pg_temp.expect_denied($$select * from public.fiqh_issues$$, 'fiqh: anon cannot read issues');
select pg_temp.expect_denied($$select * from public.fiqh_revisions$$, 'fiqh: anon cannot read revisions');
reset role;
select pg_temp.as_service();
select pg_temp.expect_denied($$delete from public.fiqh_evidences$$, 'fiqh: no hard delete, even for service_role');
reset role;

\echo 'ALL RLS TESTS PASSED'
