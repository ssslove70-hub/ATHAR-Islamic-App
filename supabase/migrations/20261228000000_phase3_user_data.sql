-- ATHAR | أَثَر — المرحلة 3: الهوية والأدوار وبيانات المستخدم مع RLS.
-- يُطبَّق على مشروع Supabase عند إنشائه (بموافقة المالك). يفترض مخطط
-- `auth` الذي يوفره Supabase (`auth.users` و`auth.uid()`)، وأدوار
-- `anon` و`authenticated`. يُختبر محليًا بـ supabase/tests/run_local.sh.

begin;

-- ---------------------------------------------------------------- الأدوار
create type public.app_role as enum (
  'user', 'teacher', 'student', 'researcher',
  'sharia_reviewer', 'sharia_approver', 'tech_admin', 'support'
);

create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text check (char_length(display_name) <= 80),
  locale text not null default 'ar' check (locale in ('ar', 'en')),
  madhab text,
  created_at timestamptz not null default now()
);

create table public.user_roles (
  user_id uuid not null references auth.users (id) on delete cascade,
  role public.app_role not null,
  granted_by uuid references auth.users (id),
  granted_at timestamptz not null default now(),
  primary key (user_id, role)
);

-- تُقرأ أدوار المستخدم الحالي دون المرور بـ RLS، كي لا تستدعي السياسات
-- نفسها. لا تعيد إلا true/false.
create function public.has_role(r public.app_role)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.user_roles
    where user_id = auth.uid() and role = r
  );
$$;

revoke all on function public.has_role(public.app_role) from public;
grant execute on function public.has_role(public.app_role) to authenticated;

-- ------------------------------------------------------ بيانات المستخدم
-- البنية نفسها في القاعدة المحلية (lib/core/database/user_data_tables.dart).
-- `owner_id` هو `auth.uid()` دائمًا؛ الحذف منطقي فقط.

create table public.bookmarks (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  ref_type text not null check (ref_type in ('ayah', 'hadith', 'dhikr', 'book_page')),
  ref_key text not null check (char_length(ref_key) between 1 and 200)
);
create unique index bookmarks_owner_ref on public.bookmarks (owner_id, ref_type, ref_key)
  where deleted_at is null;

create table public.favorites (like public.bookmarks including all);
alter table public.favorites
  add foreign key (owner_id) references auth.users (id) on delete cascade;

create table public.notes (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  ref_type text not null check (ref_type in ('ayah', 'hadith', 'dhikr', 'book_page')),
  ref_key text not null check (char_length(ref_key) between 1 and 200),
  body text not null check (char_length(body) between 1 and 20000),
  conflict_of uuid
);
create index notes_owner_ref on public.notes (owner_id, ref_type, ref_key);

create table public.reading_positions (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  scope text not null check (char_length(scope) between 1 and 40),
  ref_key text not null check (char_length(ref_key) between 1 and 200)
);
create unique index reading_positions_owner_scope on public.reading_positions (owner_id, scope)
  where deleted_at is null;

create table public.user_plans (
  id uuid primary key,
  owner_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted_at timestamptz,
  version integer not null default 1 check (version >= 1),
  kind text not null check (char_length(kind) between 1 and 40),
  title text not null check (char_length(title) between 1 and 200),
  payload jsonb not null check (jsonb_typeof(payload) = 'object'),
  status text not null check (status in ('active', 'paused', 'done'))
);
create index user_plans_owner on public.user_plans (owner_id, status);

-- --------------------------------------------- المحتوى الشرعي واعتماده
-- الحد الأدنى اللازم لفصل الصلاحيات (docs/DATABASE.md §2). لا محتوى فيه.
create table public.content_items (
  id uuid primary key default gen_random_uuid(),
  kind text not null check (kind in ('tafsir', 'dhikr', 'hadith', 'fiqh_issue', 'tajweed_lesson', 'book_excerpt')),
  ref_key text not null,
  status text not null default 'draft' check (status in ('draft', 'in_review', 'approved', 'rejected', 'retired')),
  created_by uuid not null default auth.uid() references auth.users (id),
  created_at timestamptz not null default now()
);

create table public.approvals (
  id uuid primary key default gen_random_uuid(),
  item_id uuid not null references public.content_items (id) on delete cascade,
  reviewer_id uuid not null default auth.uid() references auth.users (id),
  decision text not null check (decision in ('approved', 'rejected', 'changes_requested')),
  comment text,
  decided_at timestamptz not null default now()
);

-- ------------------------------------------------------------------ RLS
alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.bookmarks enable row level security;
alter table public.favorites enable row level security;
alter table public.notes enable row level security;
alter table public.reading_positions enable row level security;
alter table public.user_plans enable row level security;
alter table public.content_items enable row level security;
alter table public.approvals enable row level security;

-- الزائر غير المسجل لا يصل إلى أي جدول.
revoke all on all tables in schema public from anon;

-- الملف الشخصي: صاحبه فقط.
create policy profiles_own_select on public.profiles
  for select to authenticated using (id = auth.uid());
create policy profiles_own_insert on public.profiles
  for insert to authenticated with check (id = auth.uid());
create policy profiles_own_update on public.profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());

-- بيانات المستخدم: صاحبها فقط، قراءة وإدراجًا وتعديلًا. لا سياسة حذف:
-- الحذف الفعلي ممنوع، والحذف المنطقي تعديل لـ deleted_at.
do $$
declare t text;
begin
  foreach t in array array['bookmarks', 'favorites', 'notes', 'reading_positions', 'user_plans'] loop
    execute format(
      'create policy %1$s_own_select on public.%1$s for select to authenticated using (owner_id = auth.uid())', t);
    execute format(
      'create policy %1$s_own_insert on public.%1$s for insert to authenticated with check (owner_id = auth.uid())', t);
    execute format(
      'create policy %1$s_own_update on public.%1$s for update to authenticated using (owner_id = auth.uid()) with check (owner_id = auth.uid())', t);
  end loop;
end $$;

-- الأدوار: كل مستخدم يرى أدواره. tech_admin يدير الأدوار غير الشرعية
-- لغيره فقط. الأدوار الشرعية تُمنح من خارج التطبيق (service role) بقرار
-- موثق، فلا يملك tech_admin اعتماد المحتوى ولا منح من يعتمده.
create policy user_roles_own_select on public.user_roles
  for select to authenticated using (user_id = auth.uid() or public.has_role('tech_admin'));
create policy user_roles_admin_insert on public.user_roles
  for insert to authenticated with check (
    public.has_role('tech_admin')
    and user_id <> auth.uid()
    and role not in ('sharia_reviewer', 'sharia_approver', 'tech_admin')
    and granted_by = auth.uid()
  );
create policy user_roles_admin_delete on public.user_roles
  for delete to authenticated using (
    public.has_role('tech_admin')
    and user_id <> auth.uid()
    and role not in ('sharia_reviewer', 'sharia_approver', 'tech_admin')
  );

-- المحتوى: المعتمد للجميع، وغيره للمراجعين والمعتمدين فقط.
create policy content_select on public.content_items
  for select to authenticated using (
    status = 'approved'
    or public.has_role('sharia_reviewer')
    or public.has_role('sharia_approver')
  );
create policy content_insert on public.content_items
  for insert to authenticated with check (
    (public.has_role('sharia_reviewer') or public.has_role('sharia_approver'))
    and status in ('draft', 'in_review')
    and created_by = auth.uid()
  );
-- المراجع يغيّر الحالة إلا إلى «معتمد»؛ الاعتماد والرفض للمعتمد وحده.
create policy content_update on public.content_items
  for update to authenticated
  using (public.has_role('sharia_reviewer') or public.has_role('sharia_approver'))
  with check (
    public.has_role('sharia_approver')
    or (public.has_role('sharia_reviewer') and status in ('draft', 'in_review'))
  );

create policy approvals_select on public.approvals
  for select to authenticated using (
    public.has_role('sharia_reviewer') or public.has_role('sharia_approver')
  );
create policy approvals_insert on public.approvals
  for insert to authenticated with check (
    public.has_role('sharia_approver') and reviewer_id = auth.uid()
  );

commit;
