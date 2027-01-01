-- دعم المزامنة الفعلية بين Drift وPostgreSQL (docs/SYNC.md).
--
-- 1) server_updated_at: يضعه الخادم عند كل إدراج وتعديل، ولا يقبل قيمة من
--    العميل. هو مؤشر السحب، لا updated_at الذي تضعه ساعة الجهاز: جهاز يعود
--    بعد انقطاع بتغييرات قديمة الوقت، أو قرار معتمد لا يغيّر updated_at، يظهر
--    كلاهما في السحب التالي لكل جهاز.
-- 2) scholarly_withdrawn(since): سحب الاعتماد يخفي السجل عن غير صاحبه بـRLS،
--    فلا يظهر في السحب. الدالة تعيد المعرّف والحالة فقط، لما اعتُمد من قبل،
--    كي يزيل كل جهاز نسخته المحلية. لا محتوى ولا مسودة لم تُعتمد قط.
--
-- إضافي بالكامل: أعمدة بقيمة افتراضية وفهارس ومحفزات ودالة. لا حذف ولا نقل.

begin;

create function public.stamp_server_updated_at() returns trigger
language plpgsql as $$
begin
  new.server_updated_at := clock_timestamp();
  return new;
end $$;

do $$
declare
  t text;
begin
  foreach t in array array[
    'bookmarks', 'favorites', 'notes', 'reading_positions', 'user_plans',
    'scholarly_sources', 'narrators', 'hadiths', 'isnads', 'madars',
    'hadith_relations', 'scholarly_revisions'
  ] loop
    execute format(
      'alter table public.%I add column if not exists server_updated_at '
      'timestamptz not null default clock_timestamp()', t);
    execute format(
      'create index if not exists %1$s_server_updated on public.%1$I '
      '(server_updated_at, id)', t);
    -- الاسم يبدأ بـzz فيعمل بعد الحراس (محفزات BEFORE بترتيب أسمائها)، فلا
    -- يراه حارس «القرار لا يغيّر المحتوى» تغييرًا.
    execute format(
      'create trigger zz_%1$s_server_stamp before insert or update on public.%1$I '
      'for each row execute function public.stamp_server_updated_at()', t);
  end loop;
end $$;

create function public.scholarly_withdrawn(since timestamptz)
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

revoke all on function public.scholarly_withdrawn(timestamptz) from public, anon;
grant execute on function public.scholarly_withdrawn(timestamptz) to authenticated;
revoke all on function public.stamp_server_updated_at() from public, anon, authenticated;

commit;
