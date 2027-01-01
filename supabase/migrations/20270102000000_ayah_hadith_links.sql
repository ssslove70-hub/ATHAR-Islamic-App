-- آية وحديث متعلق بها بنص مصدر (المخطط المحلي v5).
--
-- ربط منقول موثق بمصدره: source_id إلزامي، ولا يُستنتج من تشابه الألفاظ.
-- يمر بالحارس نفسه (guard_scholarly) وسياسات RLS وسجل المراجعات. إضافي
-- بالكامل: جدول جديد، وتوسيع قيد قائمة الكيانات، وscholarly_withdrawn بالمنطق نفسه.

begin;

-- «السورة:الآية» موضع موجود في المصحف: عدد آيات كل سورة من بيانات Tanzil
-- المضمّنة في التطبيق (lib/features/quran/domain/ayah_counts.dart).
create function public.is_valid_ayah_key(k text)
returns boolean
language sql immutable strict set search_path = '' as $$
  select coalesce(
    k ~ '^[1-9][0-9]{0,2}:[1-9][0-9]{0,2}$'
    and split_part(k, ':', 1)::int between 1 and 114
    and split_part(k, ':', 2)::int <= (array[7,286,200,176,120,165,206,75,129,109,123,111,43,52,99,128,111,110,98,135,112,78,118,64,77,227,93,88,69,60,34,30,73,54,45,83,182,88,75,85,54,53,89,59,37,35,38,29,18,45,60,49,62,55,78,96,29,22,24,13,14,11,11,18,12,12,30,52,52,44,28,28,20,56,40,31,50,40,46,42,29,19,36,25,22,17,19,26,30,20,15,21,11,8,8,19,5,8,8,11,11,8,3,9,5,4,7,3,6,3,5,4,5,6])[split_part(k, ':', 1)::int],
    false)
$$;

create table public.ayah_hadith_links (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  ayah_key text not null check (public.is_valid_ayah_key(ayah_key)),
  hadith_id uuid not null references public.hadiths (id),
  note text,
  source_id uuid not null references public.scholarly_sources (id),
  volume text,
  page text,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected')),
  server_updated_at timestamptz not null default clock_timestamp()
);
create index ayah_hadith_links_ayah on public.ayah_hadith_links (ayah_key);

alter table public.scholarly_revisions drop constraint scholarly_revisions_entity_check;
alter table public.scholarly_revisions add constraint scholarly_revisions_entity_check
  check (entity in ('scholarly_sources', 'narrators', 'hadiths', 'isnads', 'madars',
                    'hadith_relations', 'critic_statements', 'narrator_links',
                    'ayah_hadith_links'));

do $$
declare t text;
begin
  foreach t in array array['ayah_hadith_links'] loop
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
    union all
    select 'ayah_hadith_links', a.id, a.owner_id, a.status, a.deleted_at,
           a.server_updated_at from public.ayah_hadith_links a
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
