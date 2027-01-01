-- بديل محلي للاختبار فقط لما يوفره Supabase: مخطط auth والأدوار.
-- لا يُطبَّق على مشروع حقيقي.
create role anon nologin;
create role authenticated nologin;
-- مثل Supabase: دور الخادم يتجاوز RLS ولا يملك الجداول.
create role service_role nologin bypassrls;
create schema auth;
create table auth.users (id uuid primary key);
-- مثل Supabase: يقرأ معرّف المستخدم من مطالبات الطلب.
create function auth.uid() returns uuid language sql stable as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
grant usage on schema auth to anon, authenticated, service_role;
grant execute on function auth.uid() to anon, authenticated, service_role;
grant usage on schema public to anon, authenticated, service_role;
-- مثل Supabase: كل جدول جديد في public يُمنح بكل صلاحياته لـ anon
-- وauthenticated افتراضيًا (منها TRUNCATE وTRIGGER)، وRLS هو ما يقيّد الصفوف.
-- الترحيلات تسحب ما لا يلزم صراحة.
alter default privileges in schema public
  grant all on tables to anon, authenticated, service_role;
alter default privileges in schema public
  grant all on functions to anon, authenticated, service_role;
