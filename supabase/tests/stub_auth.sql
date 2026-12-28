-- بديل محلي للاختبار فقط لما يوفره Supabase: مخطط auth والأدوار.
-- لا يُطبَّق على مشروع حقيقي.
create role anon nologin;
create role authenticated nologin;
create schema auth;
create table auth.users (id uuid primary key);
-- مثل Supabase: يقرأ معرّف المستخدم من مطالبات الطلب.
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
grant usage on schema auth to anon, authenticated;
grant execute on function auth.uid() to anon, authenticated;
grant usage on schema public to anon, authenticated;
-- مثل Supabase: كل جدول جديد في public يُمنح لـ anon وauthenticated افتراضيًا،
-- وRLS هو ما يقيّد الصفوف. الترحيل يسحب صلاحيات anon صراحة.
alter default privileges in schema public
  grant select, insert, update, delete on tables to anon, authenticated;
