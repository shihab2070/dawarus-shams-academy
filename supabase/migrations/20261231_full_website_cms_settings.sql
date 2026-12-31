create table if not exists public.site_settings (
 id integer primary key default 1 check (id=1),
 settings jsonb not null default '{}'::jsonb,
 updated_at timestamptz not null default now(),
 updated_by uuid references auth.users(id)
);
alter table public.site_settings enable row level security;
revoke all on public.site_settings from anon, authenticated;
grant select on public.site_settings to anon, authenticated;
grant insert, update on public.site_settings to authenticated;
drop policy if exists "Public read academy site settings" on public.site_settings;
create policy "Public read academy site settings" on public.site_settings for select to anon, authenticated using (true);
drop policy if exists "Academy admins update site settings" on public.site_settings;
create policy "Academy admins update site settings" on public.site_settings for all to authenticated using (exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor'))) with check (exists(select 1 from public.academy_admins a where a.user_id=(select auth.uid()) and a.role in ('admin','editor')));
insert into public.site_settings(id,settings) values(1,'{"site_name_bn":"দাউয়ারুস শাম্স নূরানীয়া মডেল একাডেমী","site_name_en":"Dawarus Shams Nooraniya Model Academy","ticker_bn":"২০২৬ শিক্ষাবর্ষের ভর্তি কার্যক্রম শুরু হয়েছে।","ticker_en":"Admission for the 2026 academic year is now open.","hero_bn":"দাউয়ারুস শাম্স নূরানীয়া মডেল একাডেমী","hero_en":"Dawarus Shams Nooraniya Model Academy","hero_text_bn":"জ্ঞান, নৈতিকতা, শৃঙ্খলা ও সৃজনশীলতার সমন্বয়ে শিক্ষার্থীদের ভবিষ্যৎ গড়ার প্রত্যয়ে প্রতিষ্ঠিত একটি আদর্শ শিক্ষা প্রতিষ্ঠান।","hero_text_en":"An ideal educational institution committed to building students’ futures through knowledge, ethics, discipline and creativity.","students_bn":"৫০০+","students_en":"500+","teachers_bn":"৭+","teachers_en":"7+","rooms_bn":"৫টি","rooms_en":"5","phone":"01759201404","email":"","address_bn":"কুটিরচর পূর্বপাড়া, কামারখন্দ, সিরাজগঞ্জ।","address_en":"Kutirchar Purbo Para, Kamarkhanda, Sirajganj.","primary_color":"#075b43","accent_color":"#0b845c","ticker_enabled":true}'::jsonb) on conflict(id) do nothing;