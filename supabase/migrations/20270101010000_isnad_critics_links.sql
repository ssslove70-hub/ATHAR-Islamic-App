-- أقوال نقاد الحديث وروابط الشيوخ والتلاميذ المنقولة (المخطط المحلي v4).
--
-- كلاهما نقل موثق بمصدره وموضعه: source_id إلزامي. لا يُستخرج منهما حكم آلي.
-- يمران بالحارس نفسه (guard_scholarly) وسياسات RLS وسجل المراجعات كبقية
-- جداول شجرة الأسانيد. إضافي بالكامل: جداول جديدة، وتوسيع قيد قائمة الكيانات
-- في scholarly_revisions، ودالتان تُستبدلان بالمنطق نفسه.

begin;

create table public.critic_statements (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  narrator_id uuid references public.narrators (id),
  isnad_id uuid references public.isnads (id),
  critic text not null check (char_length(critic) between 1 and 200),
  statement text not null check (char_length(statement) between 1 and 5000),
  source_id uuid not null references public.scholarly_sources (id),
  volume text,
  page text,
  number text,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  server_updated_at timestamptz not null default clock_timestamp(),
  check ((narrator_id is null) <> (isnad_id is null))
);
create index critic_statements_target on public.critic_statements (narrator_id, isnad_id);

create table public.narrator_links (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  shaykh_id uuid not null references public.narrators (id),
  student_id uuid not null references public.narrators (id),
  note text,
  source_id uuid not null references public.scholarly_sources (id),
  volume text,
  page text,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  server_updated_at timestamptz not null default clock_timestamp(),
  check (shaykh_id <> student_id)
);
create index narrator_links_pair on public.narrator_links (shaykh_id, student_id);

alter table public.scholarly_revisions drop constraint scholarly_revisions_entity_check;
alter table public.scholarly_revisions add constraint scholarly_revisions_entity_check
  check (entity in ('scholarly_sources', 'narrators', 'hadiths', 'isnads', 'madars',
                    'hadith_relations', 'critic_statements', 'narrator_links'));

-- الحارس نفسه، ويسجل مصدر كل سجل له مصدر عند القرار.
create or replace function public.guard_scholarly()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor uuid := public.authenticated_actor();
  approver boolean := public.is_sharia_approver(actor);
  o jsonb;
  n jsonb;
  decision boolean;
begin
  if tg_op = 'DELETE' then
    raise exception 'scholarly records are soft-deleted only' using errcode = '42501';
  end if;

  if tg_op = 'INSERT' then
    if new.status not in ('draft', 'in_review') then
      raise exception 'new scholarly records start as draft or in_review' using errcode = '42501';
    end if;
    if actor is null or new.owner_id <> actor then
      raise exception 'scholarly records are written by their authenticated author' using errcode = '42501';
    end if;
    return new;
  end if;

  if new.id <> old.id or new.owner_id <> old.owner_id or new.created_at <> old.created_at then
    raise exception 'id, owner and creation time are immutable' using errcode = '42501';
  end if;

  o := to_jsonb(old) - array['status', 'updated_at', 'version'];
  n := to_jsonb(new) - array['status', 'updated_at', 'version'];
  decision := new.status is distinct from old.status
    and (new.status in ('approved', 'rejected') or old.status in ('approved', 'rejected'));

  if decision then
    -- قرار أو سحب: المعتمد المصادق عليه وحده، دون تغيير المحتوى، ولغير ما كتبه.
    if not approver then
      raise exception 'only an authenticated sharia_approver decides' using errcode = '42501';
    end if;
    if old.owner_id = actor then
      raise exception 'an approver does not decide on their own record' using errcode = '42501';
    end if;
    if o <> n then
      raise exception 'a decision does not change the record' using errcode = '42501';
    end if;
    if old.status = 'approved' and new.status = 'rejected' then
      raise exception 'withdraw approval to in_review before rejecting' using errcode = '42501';
    end if;
    if new.status = 'approved' then
      if old.status <> 'in_review' then
        raise exception 'only records in review are approved' using errcode = '42501';
      end if;
      if tg_table_name = 'narrators' and n ? 'bio' and n ->> 'bio' is not null and n ->> 'source_id' is null then
        raise exception 'a biography is approved only with its source' using errcode = '23514';
      end if;
      if tg_table_name = 'hadith_relations' and n ->> 'source_id' is null then
        raise exception 'a relation is approved only with its source' using errcode = '23514';
      end if;
      if tg_table_name = 'hadiths' and not exists (
        select 1 from public.isnads i
        where i.hadith_id = new.id and i.status = 'approved' and i.deleted_at is null
      ) then
        raise exception 'a hadith is approved only with an approved route' using errcode = '23514';
      end if;
    end if;
    insert into public.scholarly_revisions
      (id, owner_id, created_at, updated_at, entity, row_id, action, source_id)
    values (
      gen_random_uuid(), actor, now(), now(), tg_table_name, new.id,
      case when new.status = 'approved' then 'approve'
           when new.status = 'rejected' then 'reject'
           else 'withdraw' end,
      -- مصدر السجل إن كان له مصدر (كل الجداول عدا scholarly_sources).
      (to_jsonb(new) ->> 'source_id')::uuid
    );
    return new;
  end if;

  -- تعديل من صاحبه: المعتمد مقفل، والتعديل يعيد ما في المراجعة مسودة.
  if actor is null or old.owner_id <> actor then
    raise exception 'only the author edits a scholarly record' using errcode = '42501';
  end if;
  if old.status = 'approved' then
    raise exception 'approved records are locked; withdraw approval first' using errcode = '42501';
  end if;
  if new.status not in ('draft', 'in_review') then
    raise exception 'the author moves a record only between draft and in_review' using errcode = '42501';
  end if;
  if o <> n and old.status = 'in_review' then
    new.status := 'draft';
  end if;
  return new;
end $$;
revoke all on function public.guard_scholarly() from public;

do $$
declare t text;
begin
  foreach t in array array['critic_statements', 'narrator_links'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format(
      'create trigger %1$s_guard before insert or update or delete on public.%1$I
         for each row execute function public.guard_scholarly()', t);
    execute format(
      'create trigger %1$s_no_truncate before truncate on public.%1$I
         for each statement execute function public.forbid_truncate()', t);
    execute format(
      'create policy %1$s_select on public.%1$I for select to authenticated using (
         owner_id = auth.uid()
         or (status = ''approved'' and deleted_at is null)
         or (status in (''in_review'', ''approved'', ''rejected'')
             and (public.has_role(''sharia_reviewer'') or public.has_role(''sharia_approver''))))', t);
    execute format(
      'create policy %1$s_insert on public.%1$I for insert to authenticated
         with check (owner_id = auth.uid())', t);
    execute format(
      'create policy %1$s_update on public.%1$I for update to authenticated
         using (owner_id = auth.uid()
                or (public.has_role(''sharia_approver'') and status in (''in_review'', ''approved'')))
         with check (owner_id = auth.uid() or public.has_role(''sharia_approver''))', t);
    execute format('revoke all on public.%I from anon', t);
    execute format(
      'create index %1$s_server_updated on public.%1$I (server_updated_at, id)', t);
    execute format(
      'create trigger zz_%1$s_server_stamp before insert or update on public.%1$I
         for each row execute function public.stamp_server_updated_at()', t);
  end loop;
end $$;

create or replace function public.scholarly_withdrawn(since timestamptz)
returns table (
  entity text,
  id uuid,
  owner_id uuid,
  status text,
  deleted boolean,
  server_updated_at timestamptz
)
language sql stable security definer set search_path = public as $$
  select x.entity, x.id, x.owner_id, x.status, x.deleted_at is not null,
         x.server_updated_at
  from (
    select 'scholarly_sources'::text as entity, s.id, s.owner_id, s.status,
           s.deleted_at, s.server_updated_at from public.scholarly_sources s
    union all
    select 'narrators', n.id, n.owner_id, n.status, n.deleted_at,
           n.server_updated_at from public.narrators n
    union all
    select 'hadiths', h.id, h.owner_id, h.status, h.deleted_at,
           h.server_updated_at from public.hadiths h
    union all
    select 'isnads', i.id, i.owner_id, i.status, i.deleted_at,
           i.server_updated_at from public.isnads i
    union all
    select 'madars', m.id, m.owner_id, m.status, m.deleted_at,
           m.server_updated_at from public.madars m
    union all
    select 'hadith_relations', r.id, r.owner_id, r.status, r.deleted_at,
           r.server_updated_at from public.hadith_relations r
    union all
    select 'critic_statements', c.id, c.owner_id, c.status, c.deleted_at,
           c.server_updated_at from public.critic_statements c
    union all
    select 'narrator_links', l.id, l.owner_id, l.status, l.deleted_at,
           l.server_updated_at from public.narrator_links l
  ) x
  where auth.uid() is not null
    and x.server_updated_at >= since
    and (x.status <> 'approved' or x.deleted_at is not null)
    and exists (
      select 1 from public.scholarly_revisions v
      where v.entity = x.entity and v.row_id = x.id and v.action = 'approve'
    )
  order by x.server_updated_at, x.id
$$;


commit;
