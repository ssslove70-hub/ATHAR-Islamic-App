-- ATHAR | أَثَر — تشديد حماية الاعتماد والأدوار (مراجعة PR #8).
--
-- 1. لا قرار اعتماد جديد لمحتوى معتمد: يُسحب الاعتماد رسميًا أولًا.
-- 2. لا انتحال لهوية المعتمد: كل قرار يحمل هوية صاحبه المصادق عليها
--    (دور authenticated مع auth.uid()؛ ضبط المطالبة يدويًا لا يكفي). service_role لا يسجل قرارًا ولا يمنح دورًا مميزًا.
--    الاستثناء الإداري الوحيد مسار موثوق: دوال في المخطط private لا يصل
--    إليها إلا مالك القاعدة، تشترط تبريرًا وتُسجَّل في سجل إلحاقي.
-- 3. فصل tech_admin عن الأدوار الشرعية قيد CHECK على صف واحد لكل مستخدم،
--    يحدَّث بـ upsert في معاملة المنح نفسها، فلا يتجاوزه منح متزامن مهما
--    كان مستوى العزل.

begin;

-- --------------------------------------------- المسار الإداري الموثوق
create schema if not exists private;
revoke all on schema private from public;
do $$
declare r text;
begin
  foreach r in array array['anon', 'authenticated', 'service_role'] loop
    if exists (select 1 from pg_roles where rolname = r) then
      execute format('revoke all on schema private from %I', r);
    end if;
  end loop;
end $$;

create table private.trusted_actions (
  id bigint generated always as identity primary key,
  txid bigint not null default txid_current(),
  action text not null check (action in ('record_decision', 'grant_role', 'revoke_role')),
  target_user uuid,
  role public.app_role,
  item_id uuid,
  on_behalf_of uuid,
  justification text not null check (char_length(btrim(justification)) >= 10),
  performed_by name not null default session_user,
  performed_at timestamptz not null default now()
);

create function private.forbid_change()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  raise exception '% is append-only', tg_table_name using errcode = '42501';
end $$;

create trigger trusted_actions_append_only
  before update or delete on private.trusted_actions
  for each row execute function private.forbid_change();
create trigger trusted_actions_no_truncate
  before truncate on private.trusted_actions
  for each statement execute function private.forbid_change();

-- صحيح فقط داخل معاملة سجّلت إجراءً موثوقًا بالهدف نفسه.
create function private.trusted_decision(p_item uuid, p_reviewer uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from private.trusted_actions
    where txid = txid_current() and action = 'record_decision'
      and item_id = p_item and on_behalf_of = p_reviewer
  );
$$;

create function private.trusted_role(p_action text, p_user uuid, p_role public.app_role)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from private.trusted_actions
    where txid = txid_current() and action = p_action
      and target_user = p_user and role = p_role
  );
$$;

-- نقاط الدخول الإدارية: لا تُمنح لأي دور؛ يستدعيها مالك القاعدة فقط
-- (محرر SQL في Supabase أو ترحيل)، وتُسجل هويته وتبريره.
create function private.admin_record_decision(
  p_item uuid, p_reviewer uuid, p_decision text, p_comment text, p_justification text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare new_id uuid;
begin
  insert into private.trusted_actions (action, item_id, on_behalf_of, justification)
    values ('record_decision', p_item, p_reviewer, p_justification);
  insert into public.approvals (item_id, reviewer_id, decision, comment)
    values (p_item, p_reviewer, p_decision, p_comment)
    returning id into new_id;
  return new_id;
end $$;

create function private.admin_grant_role(p_user uuid, p_role public.app_role, p_justification text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into private.trusted_actions (action, target_user, role, justification)
    values ('grant_role', p_user, p_role, p_justification);
  insert into public.user_roles (user_id, role) values (p_user, p_role);
end $$;

create function private.admin_revoke_role(p_user uuid, p_role public.app_role, p_justification text)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into private.trusted_actions (action, target_user, role, justification)
    values ('revoke_role', p_user, p_role, p_justification);
  delete from public.user_roles where user_id = p_user and role = p_role;
end $$;

revoke all on all functions in schema private from public;

-- -------------------------------------- الهوية المصادق عليها فقط
-- auth.uid() يقرأ إعدادًا يستطيع أي دور ضبطه (set_config). فالهوية لا تُقبل
-- إلا من دور authenticated الذي تضبطه بوابة Supabase من رمز JWT موقّع.
-- service_role أو غيره بلا هوية، ولا يعمل إلا عبر المسار الموثوق.
create function public.authenticated_actor()
returns uuid
language sql
stable
set search_path = ''
as $$
  select case when current_setting('role', true) = 'authenticated'
              then auth.uid() end;
$$;

-- ------------------------------------------------------ المحتوى
create or replace function public.guard_content_items()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := public.authenticated_actor();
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

-- ------------------------------------------------- قرارات الاعتماد
create or replace function public.guard_approvals()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := public.authenticated_actor();
  item_status text;
begin
  if tg_op <> 'INSERT' then
    raise exception 'approvals are append-only' using errcode = '42501';
  end if;
  if not public.is_sharia_approver(new.reviewer_id) then
    raise exception 'approval decisions require a sharia_approver' using errcode = '42501';
  end if;
  if actor is null then
    -- لا هوية مصادق عليها (service_role أو المالك): المسار الموثوق فقط.
    if not private.trusted_decision(new.item_id, new.reviewer_id) then
      raise exception 'decisions are recorded by the authenticated approver; use the trusted admin path'
        using errcode = '42501';
    end if;
  elsif new.reviewer_id <> actor then
    raise exception 'an approver signs only for themselves' using errcode = '42501';
  end if;
  -- قفل صف المحتوى يسلسل القرار مع أي اعتماد أو سحب متزامن.
  select c.revision, c.status into new.item_revision, item_status
    from public.content_items c where c.id = new.item_id
    for update;
  if not found then
    raise exception 'unknown content item' using errcode = '23503';
  end if;
  if item_status = 'approved' then
    raise exception 'content is approved; withdraw approval before recording a new decision'
      using errcode = '42501';
  end if;
  new.decided_at := now();
  return new;
end $$;

-- ------------------------------------------------------ الأدوار
create or replace function public.guard_user_roles()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := public.authenticated_actor();
  r public.app_role;
  target uuid;
  privileged boolean;
begin
  if tg_op = 'UPDATE' then
    raise exception 'roles are granted or revoked, not edited' using errcode = '42501';
  end if;
  if tg_op = 'DELETE' then
    r := old.role; target := old.user_id;
  else
    r := new.role; target := new.user_id;
  end if;
  privileged := r in ('sharia_reviewer', 'sharia_approver', 'tech_admin');

  if actor is not null then
    if target = actor then
      raise exception 'users cannot change their own roles' using errcode = '42501';
    end if;
    if privileged then
      raise exception 'privileged roles are granted through the trusted admin path only'
        using errcode = '42501';
    end if;
  elsif privileged and not private.trusted_role(
          case tg_op when 'INSERT' then 'grant_role' else 'revoke_role' end, target, r) then
    raise exception 'privileged roles are granted through the trusted admin path only'
      using errcode = '42501';
  end if;

  if tg_op = 'INSERT' then
    -- رسالة واضحة في الحالة المعتادة؛ الضمان الفعلي في role_separation.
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

-- --------------------------------------------- فصل المهام كقيد
create table private.role_separation (
  user_id uuid primary key,
  tech_admin integer not null default 0 check (tech_admin >= 0),
  sharia integer not null default 0 check (sharia >= 0),
  constraint tech_admin_never_with_sharia check (not (tech_admin > 0 and sharia > 0))
);

insert into private.role_separation (user_id, tech_admin, sharia)
  select user_id,
         count(*) filter (where role = 'tech_admin'),
         count(*) filter (where role in ('sharia_reviewer', 'sharia_approver'))
    from public.user_roles
    group by user_id;

create function private.track_role_separation()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    insert into private.role_separation as s (user_id, tech_admin, sharia)
      values (new.user_id,
              (new.role = 'tech_admin')::int,
              (new.role in ('sharia_reviewer', 'sharia_approver'))::int)
      on conflict (user_id) do update
        set tech_admin = s.tech_admin + excluded.tech_admin,
            sharia = s.sharia + excluded.sharia;
  else
    update private.role_separation
      set tech_admin = tech_admin - (old.role = 'tech_admin')::int,
          sharia = sharia - (old.role in ('sharia_reviewer', 'sharia_approver'))::int
      where user_id = old.user_id;
  end if;
  return null;
end $$;
revoke all on function private.track_role_separation() from public;

create trigger user_roles_separation
  after insert or delete on public.user_roles
  for each row execute function private.track_role_separation();

commit;
