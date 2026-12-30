-- Academy admin auth/RLS and student result privacy
create table if not exists public.academy_admins (user_id uuid primary key references auth.users(id) on delete cascade, email text not null unique, role text not null default 'admin' check (role in ('admin','editor')), created_at timestamptz not null default now());
alter table public.academy_admins enable row level security;
revoke all on public.academy_admins from anon, authenticated;
grant select on public.academy_admins to authenticated;
drop policy if exists "Admins can read own access" on public.academy_admins;
create policy "Admins can read own access" on public.academy_admins for select to authenticated using (user_id = (select auth.uid()));
create or replace function public.is_academy_admin() returns boolean language sql stable security invoker set search_path = '' as $$ select exists (select 1 from public.academy_admins a where a.user_id = (select auth.uid()) and a.role in ('admin','editor')); $$;
revoke all on function public.is_academy_admin() from public, anon;
grant execute on function public.is_academy_admin() to authenticated;
drop policy if exists "Admins manage notices" on public.notices;
create policy "Admins manage notices" on public.notices for all to authenticated using (public.is_academy_admin()) with check (public.is_academy_admin());
drop policy if exists "Admins manage teachers" on public.teachers;
create policy "Admins manage teachers" on public.teachers for all to authenticated using (public.is_academy_admin()) with check (public.is_academy_admin());
drop policy if exists "Public Read Results" on public.student_results;
revoke all on public.student_results from anon, authenticated;
grant select, insert, update, delete on public.student_results to authenticated;
drop policy if exists "Admins manage student results" on public.student_results;
create policy "Admins manage student results" on public.student_results for all to authenticated using (public.is_academy_admin()) with check (public.is_academy_admin());
create or replace function public.lookup_student_result(p_student_name text, p_roll_number text, p_registration_number text) returns table (student_name text, class_name text, exam_name text, year text, roll_number text, bangla integer, english integer, math integer, islam integer, science integer, social_science integer, gpa text, status text) language sql stable security definer set search_path = '' as $$ select r.student_name,r.class_name,r.exam_name,r.year,r.roll_number,r.bangla,r.english,r.math,r.islam,r.science,r.social_science,r.gpa,r.status from public.student_results r where lower(trim(r.student_name))=lower(trim(p_student_name)) and trim(r.roll_number)=trim(p_roll_number) and trim(r.registration_number)=trim(p_registration_number) limit 1; $$;
revoke all on function public.lookup_student_result(text,text,text) from public;
grant execute on function public.lookup_student_result(text,text,text) to anon, authenticated;
-- Fix advisor finding: this event-trigger helper should not be callable through the public RPC API.
revoke execute on function public.rls_auto_enable() from public, anon, authenticated;