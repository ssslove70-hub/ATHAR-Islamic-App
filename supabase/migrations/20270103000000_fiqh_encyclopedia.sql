-- موسوعة المسائل الفقهية (المخطط المحلي v6).
--
-- المسائل وأقوال المذاهب والعلماء وأدلتها، وطبقتا التحليل والترجيح بقلم محرر.
-- كل قول ودليل بمصدره إلزاميًا (source_id)، ولا حكم ولا ترجيح آلي. تمر الجداول
-- بالحارس نفسه (guard_scholarly) وRLS وسجل المراجعات scholarly_revisions،
-- ويعرض المنظور fiqh_revisions سجلها دون جدول مكرر. إضافي بالكامل، مع توسيع
-- قيد نوع المرجع في favorites ليقبل «fiqh_issue».

begin;

create table public.fiqh_issues (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  title text not null check (char_length(title) between 1 and 300),
  description text,
  chapter text not null check (char_length(chapter) between 1 and 60),
  topic text,
  classification text,
  keywords text,
  search_text text not null,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  server_updated_at timestamptz not null default clock_timestamp()
);
create index fiqh_issues_chapter on public.fiqh_issues (chapter);

-- قول لمذهب (مفتاح حر: hanafi وmaliki وshafii وhanbali وغيرها) أو لعالم.
-- internal_note للرواية أو الوجه داخل المذهب: لا يُفترض اتفاق المذهب.
create table public.fiqh_positions (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  issue_id uuid not null references public.fiqh_issues (id),
  school text check (school is null or school ~ '^[a-z_]{2,40}$'),
  scholar text,
  position text not null check (char_length(position) between 1 and 2000),
  quoted_text text not null check (char_length(quoted_text) between 1 and 20000),
  internal_note text,
  source_id uuid not null references public.scholarly_sources (id),
  volume text,
  page text,
  search_text text not null,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  server_updated_at timestamptz not null default clock_timestamp(),
  check (school is not null or scholar is not null)
);
create index fiqh_positions_issue on public.fiqh_positions (issue_id);

create table public.fiqh_evidences (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  issue_id uuid not null references public.fiqh_issues (id),
  position_id uuid references public.fiqh_positions (id),
  kind text not null check (kind in ('quran', 'hadith', 'ijma', 'qiyas', 'other')),
  ayah_key text check (ayah_key is null or public.is_valid_ayah_key(ayah_key)),
  hadith_id uuid references public.hadiths (id),
  evidence_text text not null check (char_length(evidence_text) between 1 and 20000),
  source_id uuid not null references public.scholarly_sources (id),
  volume text,
  page text,
  takhrij_source_id uuid references public.scholarly_sources (id),
  takhrij_volume text,
  takhrij_page text,
  istidlal text,
  notes text,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  server_updated_at timestamptz not null default clock_timestamp(),
  check (kind <> 'quran' or ayah_key is not null),
  check (kind <> 'hadith' or hadith_id is not null),
  check (takhrij_source_id is not null or (takhrij_volume is null and takhrij_page is null))
);
create index fiqh_evidences_issue on public.fiqh_evidences (issue_id, position_id);

create table public.fiqh_editorial_notes (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  issue_id uuid not null references public.fiqh_issues (id),
  kind text not null check (kind in ('analysis', 'tarjih')),
  body text not null check (char_length(body) between 1 and 20000),
  source_id uuid references public.scholarly_sources (id),
  volume text,
  page text,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  server_updated_at timestamptz not null default clock_timestamp()
);
create index fiqh_editorial_notes_issue on public.fiqh_editorial_notes (issue_id);

alter table public.scholarly_revisions drop constraint scholarly_revisions_entity_check;
alter table public.scholarly_revisions add constraint scholarly_revisions_entity_check
  check (entity in ('scholarly_sources', 'narrators', 'hadiths', 'isnads', 'madars',
                    'hadith_relations', 'critic_statements', 'narrator_links',
                    'ayah_hadith_links', 'fiqh_issues', 'fiqh_positions',
                    'fiqh_evidences', 'fiqh_editorial_notes'));

do $$
declare t text;
begin
  foreach t in array array['fiqh_issues', 'fiqh_positions', 'fiqh_evidences', 'fiqh_editorial_notes'] loop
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

-- سجل تعديلات الموسوعة ومراجعاتها واعتمادها ومصدر كل قرار: منظور على السجل
-- الموحد، بسياساته (security_invoker)، لا جدول مكرر.
create view public.fiqh_revisions with (security_invoker = true) as
  select id, owner_id, created_at, updated_at, entity, row_id, action, note, source_id
  from public.scholarly_revisions
  where entity like 'fiqh\_%';
revoke all on public.fiqh_revisions from anon;
grant select on public.fiqh_revisions to authenticated;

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
    union all
    select 'ayah_hadith_links', a.id, a.owner_id, a.status, a.deleted_at,
           a.server_updated_at from public.ayah_hadith_links a
    union all
    select 'fiqh_issues', f.id, f.owner_id, f.status, f.deleted_at,
           f.server_updated_at from public.fiqh_issues f
    union all
    select 'fiqh_positions', p.id, p.owner_id, p.status, p.deleted_at,
           p.server_updated_at from public.fiqh_positions p
    union all
    select 'fiqh_evidences', e.id, e.owner_id, e.status, e.deleted_at,
           e.server_updated_at from public.fiqh_evidences e
    union all
    select 'fiqh_editorial_notes', d.id, d.owner_id, d.status, d.deleted_at,
           d.server_updated_at from public.fiqh_editorial_notes d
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

-- المفضلة تقبل مسائل الموسوعة. اسم القيد منسوخ من bookmarks (LIKE)، فيُبحث عنه.
do $$
declare c text;
begin
  for c in
    select conname from pg_constraint
    where conrelid = 'public.favorites'::regclass and contype = 'c'
      and pg_get_constraintdef(oid) like '%ref_type%'
  loop
    execute format('alter table public.favorites drop constraint %I', c);
  end loop;
end $$;
alter table public.favorites add constraint favorites_ref_type_check
  check (ref_type in ('ayah', 'hadith', 'dhikr', 'book_page', 'fiqh_issue'));

commit;
