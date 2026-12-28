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
-- الأدوار الشرعية والإدارية تُمنح بصلاحية الخادم (service role)، أي هنا
-- بمالك القاعدة قبل التبديل إلى authenticated.
insert into public.user_roles (user_id, role) values
  ('00000000-0000-4000-8000-0000000000ad', 'tech_admin'),
  ('00000000-0000-4000-8000-0000000000e1', 'sharia_reviewer'),
  ('00000000-0000-4000-8000-0000000000e2', 'sharia_approver');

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
  exception when insufficient_privilege or check_violation then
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

\echo 'ALL RLS TESTS PASSED'
