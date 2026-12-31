-- Least privilege: editors manage public content; only admins manage student academic records.
create or replace function public.is_academy_full_admin()
returns boolean language sql stable security invoker set search_path = ''
as $$
  select exists (
    select 1 from public.academy_admins a
    where a.user_id = (select auth.uid()) and a.role = 'admin'
  );
$$;
revoke all on function public.is_academy_full_admin() from public, anon;
grant execute on function public.is_academy_full_admin() to authenticated;
drop policy if exists "Admins manage student results" on public.student_results;
create policy "Admins manage student results" on public.student_results
  for all to authenticated
  using (public.is_academy_full_admin())
  with check (public.is_academy_full_admin());
