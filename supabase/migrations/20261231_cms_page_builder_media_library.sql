create table if not exists public.cms_pages (
 id uuid primary key default gen_random_uuid(),
 slug text not null unique check (slug ~ '^[a-z0-9-]{1,80}$'),
 title_bn text not null default '',
 title_en text not null default '',
 intro_bn text not null default '',
 intro_en text not null default '',
 sections jsonb not null default '[]'::jsonb check (jsonb_typeof(sections)='array'),
 published boolean not null default false,
 updated_at timestamptz not null default now(),
 updated_by uuid references auth.users(id)
);
alter table public.cms_pages enable row level security;
revoke all on public.cms_pages from anon, authenticated;
grant select on public.cms_pages to anon, authenticated;
grant insert, update, delete on public.cms_pages to authenticated;
drop policy if exists "Public read published CMS pages" on public.cms_pages;
create policy "Public read published CMS pages" on public.cms_pages for select to anon, authenticated using (published=true or exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor')));
drop policy if exists "Academy admins manage CMS pages" on public.cms_pages;
create policy "Academy admins manage CMS pages" on public.cms_pages for all to authenticated using (exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor'))) with check (exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor')));
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values('academy-media','academy-media',true,5242880,array['image/jpeg','image/png','image/webp','image/gif']) on conflict(id) do update set public=true,file_size_limit=5242880,allowed_mime_types=array['image/jpeg','image/png','image/webp','image/gif'];
drop policy if exists "Public view academy media" on storage.objects;
create policy "Public view academy media" on storage.objects for select to anon,authenticated using (bucket_id='academy-media');
drop policy if exists "Academy admins upload media" on storage.objects;
create policy "Academy admins upload media" on storage.objects for insert to authenticated with check (bucket_id='academy-media' and exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor')));
drop policy if exists "Academy admins update media" on storage.objects;
create policy "Academy admins update media" on storage.objects for update to authenticated using (bucket_id='academy-media' and exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor'))) with check (bucket_id='academy-media' and exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor')));
drop policy if exists "Academy admins delete media" on storage.objects;
create policy "Academy admins delete media" on storage.objects for delete to authenticated using (bucket_id='academy-media' and exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor')));
