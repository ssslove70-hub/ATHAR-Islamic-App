-- ATHAR | أَثَر — شجرة الأسانيد ومداراتها (نظير المخطط المحلي v3).
--
-- - كل مستخدم مصادق يُدخل مسودات باسمه، ويراها هو فقط حتى ترسل للمراجعة.
-- - المراجع والمعتمد الشرعيان يقرآن ما في المراجعة.
-- - «معتمد» و«مردود» قرار sharia_approver المصادق عليه وحده
--   (public.authenticated_actor، PR #8)، لا صاحب السجل ولا service_role،
--   ويسجل القرار في scholarly_revisions.
-- - الاعتماد يشترط المصدر: الإسناد والمدار والعلاقة بمصدرها، والترجمة
--   بمصدرها، والحديث بطريق معتمد واحد على الأقل.
-- - المعتمد لا يعدل؛ يُسحب اعتماده أولًا. لا حذف فعلي ولا TRUNCATE.
-- - لا حكم آلي: الجداول تخزن المنقول والتحرير، والتحليل يحسب عند العرض.

begin;

create table public.scholarly_sources (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  title text not null check (char_length(title) between 1 and 300),
  author text,
  edition text,
  publisher text,
  search_text text not null,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected'))
);

create table public.narrators (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  name text not null check (char_length(name) between 1 and 200),
  kunya text,
  nisba text,
  tabaqa integer check (tabaqa between 1 and 20),
  death_ah integer check (death_ah between 1 and 1500),
  bio text,
  source_id uuid references public.scholarly_sources (id),
  volume text,
  page text,
  search_name text not null,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  merged_into uuid references public.narrators (id),
  constraint narrators_bio_has_source check (bio is null or source_id is not null),
  constraint narrators_not_self_merged check (merged_into is null or merged_into <> id)
);
create index narrators_search on public.narrators (search_name);

create table public.hadiths (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  title text not null check (char_length(title) between 1 and 200),
  matn text not null check (char_length(matn) between 1 and 20000),
  search_matn text not null,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected'))
);

create table public.isnads (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  hadith_id uuid not null references public.hadiths (id),
  source_id uuid not null references public.scholarly_sources (id),
  volume text,
  page text,
  number text,
  raw_text text not null check (char_length(raw_text) between 1 and 5000),
  matn_text text,
  chain jsonb not null check (jsonb_typeof(chain) = 'array' and jsonb_array_length(chain) > 0),
  provenance text not null default 'transmitted' check (provenance in ('transmitted', 'automated', 'editorial')),
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected'))
);
create index isnads_hadith on public.isnads (hadith_id);

create table public.madars (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  hadith_id uuid not null references public.hadiths (id),
  narrator_id uuid not null references public.narrators (id),
  rationale text not null check (char_length(rationale) between 1 and 5000),
  critic_quote text,
  source_id uuid not null references public.scholarly_sources (id),
  volume text,
  page text,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected'))
);
create index madars_hadith on public.madars (hadith_id);

create table public.hadith_relations (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  hadith_id uuid not null references public.hadiths (id),
  related_hadith_id uuid not null references public.hadiths (id),
  kind text not null check (kind in ('mutabaa', 'shahid')),
  note text,
  source_id uuid references public.scholarly_sources (id),
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  check (hadith_id <> related_hadith_id)
);

-- سجل إلحاقي لكل تعديل ومراجعة وقرار.
create table public.scholarly_revisions (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  entity text not null check (entity in ('scholarly_sources', 'narrators', 'hadiths', 'isnads', 'madars', 'hadith_relations')),
  row_id uuid not null,
  action text not null check (char_length(action) between 1 and 40),
  note text,
  source_id uuid references public.scholarly_sources (id)
);
create index scholarly_revisions_row on public.scholarly_revisions (entity, row_id);

-- --------------------------------------------------------- حارس الحالة
create function public.guard_scholarly()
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
      case when tg_table_name in ('isnads', 'madars', 'hadith_relations', 'narrators')
           then (to_jsonb(new) ->> 'source_id')::uuid end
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

create function public.guard_scholarly_revisions()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op <> 'INSERT' then
    raise exception 'scholarly_revisions is append-only' using errcode = '42501';
  end if;
  -- يكتبه صاحبه المصادق عليه، أو حارس القرار (security definer) باسم المعتمد.
  if public.authenticated_actor() is distinct from new.owner_id
     and pg_trigger_depth() < 2 then
    raise exception 'revisions are written by their authenticated author' using errcode = '42501';
  end if;
  return new;
end $$;
revoke all on function public.guard_scholarly_revisions() from public;

do $$
declare t text;
begin
  foreach t in array array['scholarly_sources', 'narrators', 'hadiths', 'isnads', 'madars', 'hadith_relations'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format(
      'create trigger %1$s_guard before insert or update or delete on public.%1$I
         for each row execute function public.guard_scholarly()', t);
    execute format(
      'create trigger %1$s_no_truncate before truncate on public.%1$I
         for each statement execute function public.forbid_truncate()', t);
    -- القراءة: ما كتبه، وكل معتمد، وما في المراجعة للمراجع والمعتمد.
    execute format(
      'create policy %1$s_select on public.%1$I for select to authenticated using (
         owner_id = auth.uid()
         or (status = ''approved'' and deleted_at is null)
         or (status in (''in_review'', ''approved'', ''rejected'')
             and (public.has_role(''sharia_reviewer'') or public.has_role(''sharia_approver''))))', t);
    execute format(
      'create policy %1$s_insert on public.%1$I for insert to authenticated
         with check (owner_id = auth.uid())', t);
    -- التعديل لصاحبه، والقرار للمعتمد على ما في المراجعة أو المعتمد؛
    -- وتفاصيل ما يُسمح به في guard_scholarly.
    execute format(
      'create policy %1$s_update on public.%1$I for update to authenticated
         using (owner_id = auth.uid()
                or (public.has_role(''sharia_approver'') and status in (''in_review'', ''approved'')))
         with check (owner_id = auth.uid() or public.has_role(''sharia_approver''))', t);
    execute format('revoke all on public.%I from anon', t);
  end loop;
end $$;

alter table public.scholarly_revisions enable row level security;
create trigger scholarly_revisions_guard
  before insert or update or delete on public.scholarly_revisions
  for each row execute function public.guard_scholarly_revisions();
create trigger scholarly_revisions_no_truncate
  before truncate on public.scholarly_revisions
  for each statement execute function public.forbid_truncate();
create policy scholarly_revisions_select on public.scholarly_revisions
  for select to authenticated using (
    owner_id = auth.uid()
    or public.has_role('sharia_reviewer')
    or public.has_role('sharia_approver')
  );
create policy scholarly_revisions_insert on public.scholarly_revisions
  for insert to authenticated with check (owner_id = auth.uid());
revoke all on public.scholarly_revisions from anon;

commit;
