-- ATHAR | أَثَر — المرحلة 3: حماية الاعتماد الشرعي والأدوار في قاعدة البيانات.
--
-- سياسات RLS تحدد الصفوف التي يصل إليها العميل، لكنها لا تُطبَّق على
-- الأدوار التي تتجاوزها (service_role أو مالك القاعدة). لذلك قواعد الاعتماد
-- هنا مشغّلات BEFORE تعمل مع كل كتابة، أيًا كان الدور، ولا يملك العميل
-- تعطيلها (ليس مالك الجداول، وسُحبت منه صلاحية TRIGGER).
--
-- القواعد:
-- 1. المحتوى يُنشأ مسودة أو قيد المراجعة فقط.
-- 2. لا يصير «معتمدًا» إلا إذا كان آخر قرار مسجل في approvals للمراجعة
--    الحالية من المحتوى (revision) «approved» من حامل sharia_approver،
--    وكان المنفِّذ نفسه sharia_approver.
-- 3. المحتوى المعتمد لا يُعدَّل. سحب الاعتماد لـ sharia_approver وحده،
--    ويرفع revision فيحتاج أي اعتماد لاحق قرارًا جديدًا.
-- 4. approvals سجل إلحاقي: لا تعديل ولا حذف ولا TRUNCATE.
-- 5. الأدوار المميزة (sharia_reviewer, sharia_approver, tech_admin) لا
--    يمنحها مستخدم من التطبيق، ولا يغيّر أحد أدوار نفسه، وtech_admin لا
--    يجتمع مع دور شرعي.

begin;

-- ---------------------------------------------- الصلاحيات الخطرة
-- Supabase يمنح anon وauthenticated كل الصلاحيات على الجداول، وRLS لا يمنع
-- TRUNCATE، وTRIGGER تتيح إنشاء مشغّلات. لا حاجة للعميل بأي منها.
revoke truncate, trigger, references on all tables in schema public from anon, authenticated;
alter default privileges in schema public
  revoke truncate, trigger, references on tables from anon, authenticated;

-- ------------------------------------------------------ الأعمدة
alter table public.content_items
  add column revision integer not null default 1 check (revision >= 1);
alter table public.approvals
  add column item_revision integer not null default 0,
  add column seq bigint generated always as identity;

-- ---------------------------------------------------- مساعدات
create function public.is_sharia_approver(uid uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select uid is not null and exists (
    select 1 from public.user_roles
    where user_id = uid and role = 'sharia_approver'
  );
$$;
revoke all on function public.is_sharia_approver(uuid) from public;

-- ------------------------------------------------------ المحتوى
create function public.guard_content_items()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := auth.uid();
  last_decision text;
  last_reviewer uuid;
begin
  if tg_op = 'DELETE' then
    raise exception 'content is retired, not deleted' using errcode = '42501';
  end if;

  if tg_op = 'INSERT' then
    if new.status not in ('draft', 'in_review') then
      raise exception 'new content must be draft or in_review' using errcode = '42501';
    end if;
    new.revision := 1;
    return new;
  end if;

  -- UPDATE
  if new.id <> old.id or new.created_by <> old.created_by
     or new.created_at <> old.created_at then
    raise exception 'content identity is immutable' using errcode = '42501';
  end if;
  -- رقم المراجعة يحدده الخادم وحده.
  new.revision := old.revision;

  if old.status = 'approved' then
    if new.kind <> old.kind or new.ref_key <> old.ref_key then
      raise exception 'approved content cannot be edited' using errcode = '42501';
    end if;
    if new.status <> 'approved' then
      if not public.is_sharia_approver(actor) then
        raise exception 'only a sharia_approver can withdraw approval' using errcode = '42501';
      end if;
      new.revision := old.revision + 1;
    end if;
    return new;
  end if;

  if new.kind <> old.kind or new.ref_key <> old.ref_key then
    new.revision := old.revision + 1;
  end if;

  if new.status = 'approved' then
    if not public.is_sharia_approver(actor) then
      raise exception 'only a sharia_approver can approve content' using errcode = '42501';
    end if;
    select a.decision, a.reviewer_id into last_decision, last_reviewer
      from public.approvals a
      where a.item_id = new.id and a.item_revision = new.revision
      order by a.seq desc
      limit 1;
    if last_decision is distinct from 'approved'
       or not public.is_sharia_approver(last_reviewer) then
      raise exception 'approval requires a recorded approved decision by a sharia_approver for this revision'
        using errcode = '42501';
    end if;
  end if;
  return new;
end $$;
revoke all on function public.guard_content_items() from public;

create trigger content_items_guard
  before insert or update or delete on public.content_items
  for each row execute function public.guard_content_items();

-- ------------------------------------------------- قرارات الاعتماد
create function public.guard_approvals()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := auth.uid();
begin
  if tg_op <> 'INSERT' then
    raise exception 'approvals are append-only' using errcode = '42501';
  end if;
  if not public.is_sharia_approver(new.reviewer_id) then
    raise exception 'approval decisions require a sharia_approver' using errcode = '42501';
  end if;
  if actor is not null and new.reviewer_id <> actor then
    raise exception 'an approver signs only for themselves' using errcode = '42501';
  end if;
  -- القرار يخص المراجعة الحالية من المحتوى، ووقته وقت الخادم.
  select c.revision into new.item_revision
    from public.content_items c where c.id = new.item_id;
  if not found then
    raise exception 'unknown content item' using errcode = '23503';
  end if;
  new.decided_at := now();
  return new;
end $$;
revoke all on function public.guard_approvals() from public;

create function public.forbid_truncate()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception '% cannot be truncated', tg_table_name using errcode = '42501';
end $$;
revoke all on function public.forbid_truncate() from public;

create trigger approvals_guard
  before insert or update or delete on public.approvals
  for each row execute function public.guard_approvals();
create trigger approvals_no_truncate
  before truncate on public.approvals
  for each statement execute function public.forbid_truncate();
create trigger content_items_no_truncate
  before truncate on public.content_items
  for each statement execute function public.forbid_truncate();

-- ------------------------------------------------------ الأدوار
create function public.guard_user_roles()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := auth.uid();
  r public.app_role;
  target uuid;
begin
  if tg_op = 'UPDATE' then
    raise exception 'roles are granted or revoked, not edited' using errcode = '42501';
  end if;
  if tg_op = 'DELETE' then
    r := old.role; target := old.user_id;
  else
    r := new.role; target := new.user_id;
  end if;

  -- طلب من مستخدم في التطبيق (auth.uid() معروف).
  if actor is not null then
    if target = actor then
      raise exception 'users cannot change their own roles' using errcode = '42501';
    end if;
    if r in ('sharia_reviewer', 'sharia_approver', 'tech_admin') then
      raise exception 'privileged roles are granted server-side only' using errcode = '42501';
    end if;
  end if;

  if tg_op = 'INSERT' then
    -- فصل المهام: الإدارة التقنية لا تجتمع مع دور شرعي.
    if r = 'tech_admin' and exists (
      select 1 from public.user_roles
      where user_id = target and role in ('sharia_reviewer', 'sharia_approver')
    ) then
      raise exception 'tech_admin cannot hold a sharia role' using errcode = '42501';
    end if;
    if r in ('sharia_reviewer', 'sharia_approver') and exists (
      select 1 from public.user_roles where user_id = target and role = 'tech_admin'
    ) then
      raise exception 'a sharia role cannot be held by a tech_admin' using errcode = '42501';
    end if;
    return new;
  end if;
  return old;
end $$;
revoke all on function public.guard_user_roles() from public;

create trigger user_roles_guard
  before insert or update or delete on public.user_roles
  for each row execute function public.guard_user_roles();
create trigger user_roles_no_truncate
  before truncate on public.user_roles
  for each statement execute function public.forbid_truncate();

-- -------------------------------------------------- RLS أدق للمراجع
-- المراجع لا يصل إلى المحتوى المعتمد للتعديل أصلًا؛ المشغّل يمنعه أيضًا.
drop policy content_update on public.content_items;
create policy content_update on public.content_items
  for update to authenticated
  using (
    public.has_role('sharia_approver')
    or (public.has_role('sharia_reviewer') and status <> 'approved')
  )
  with check (
    public.has_role('sharia_approver')
    or (public.has_role('sharia_reviewer') and status in ('draft', 'in_review'))
  );

commit;
