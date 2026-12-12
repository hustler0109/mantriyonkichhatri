-- =====================================================================================
--  Mantriyon Ki Chhatri — database setup (STEP 1 of 3)
--  Supabase → SQL Editor → New query → paste this whole file → Run. Safe to run again.
-- =====================================================================================
create extension if not exists pgcrypto;

create table if not exists public.admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Administrator',
  role text not null default 'editor' check (role in ('owner','editor')),
  created_at timestamptz not null default now());

create or replace function public.is_admin() returns boolean language sql stable security definer set search_path = public as
$$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;
create or replace function public.is_owner() returns boolean language sql stable security definer set search_path = public as
$$ select exists (select 1 from public.admins where user_id = auth.uid() and role = 'owner') $$;
grant execute on function public.is_admin(), public.is_owner() to anon, authenticated;

create table if not exists public.folders (
  id uuid primary key default gen_random_uuid(), module text not null,
  name_en text not null default '', name_hi text not null default '',
  desc_en text not null default '', desc_hi text not null default '',
  cover_path text, sort integer not null default 0, published boolean not null default false,
  created_at timestamptz not null default now());
create table if not exists public.items (
  id uuid primary key default gen_random_uuid(), module text not null,
  folder_id uuid references public.folders(id) on delete cascade,
  title_en text not null default '', title_hi text not null default '',
  body_en text not null default '', body_hi text not null default '',
  label_en text not null default '', label_hi text not null default '',
  link_url text, media_path text, sort integer not null default 0, published boolean not null default false,
  created_at timestamptz not null default now());
create table if not exists public.page_content (
  page text not null, key text not null, status text not null default 'draft' check (status in ('draft','published')),
  en text, hi text, media_path text, updated_at timestamptz not null default now(),
  primary key (page, key, status));
create table if not exists public.settings (key text primary key, value jsonb not null default '{}'::jsonb);

-- make older versions of these tables compatible (adds anything missing)
alter table public.folders add column if not exists module text not null default '';
alter table public.folders add column if not exists name_en text not null default '';
alter table public.folders add column if not exists name_hi text not null default '';
alter table public.folders add column if not exists desc_en text not null default '';
alter table public.folders add column if not exists desc_hi text not null default '';
alter table public.folders add column if not exists cover_path text;
alter table public.folders add column if not exists sort integer not null default 0;
alter table public.folders add column if not exists published boolean not null default false;
alter table public.folders add column if not exists created_at timestamptz not null default now();
alter table public.items add column if not exists module text not null default '';
alter table public.items add column if not exists folder_id uuid references public.folders(id) on delete cascade;
alter table public.items add column if not exists title_en text not null default '';
alter table public.items add column if not exists title_hi text not null default '';
alter table public.items add column if not exists body_en text not null default '';
alter table public.items add column if not exists body_hi text not null default '';
alter table public.items add column if not exists label_en text not null default '';
alter table public.items add column if not exists label_hi text not null default '';
alter table public.items add column if not exists link_url text;
alter table public.items add column if not exists media_path text;
alter table public.items add column if not exists sort integer not null default 0;
alter table public.items add column if not exists published boolean not null default false;
alter table public.items add column if not exists created_at timestamptz not null default now();
alter table public.page_content add column if not exists media_path text;
alter table public.page_content add column if not exists updated_at timestamptz not null default now();
create index if not exists items_module_idx on public.items (module, published, sort);
create index if not exists items_folder_idx on public.items (folder_id);
create index if not exists folders_module_idx on public.folders (module, published, sort);

-- visitor statistics
create table if not exists public.visits (
  id bigint generated always as identity primary key, visitor text not null, page text not null,
  country text, city text, created_at timestamptz not null default now());
create index if not exists visits_created_idx on public.visits (created_at);
create index if not exists visits_visitor_idx on public.visits (visitor, page, created_at);

create or replace function public.track_visit(p_page text, p_visitor text, p_country text default null, p_city text default null)
returns void language plpgsql security definer set search_path = public as $$
begin
  if p_page is null or p_visitor is null or length(p_visitor) not between 8 and 64 then return; end if;
  if exists (select 1 from public.visits where visitor = p_visitor and page = left(p_page,200) and created_at > now() - interval '30 seconds') then return; end if;
  insert into public.visits (visitor, page, country, city)
  values (p_visitor, left(p_page,200), nullif(upper(left(p_country,2)),''), nullif(left(p_city,80),''));
end $$;
grant execute on function public.track_visit(text,text,text,text) to anon, authenticated;

create or replace function public.visit_stats() returns jsonb language plpgsql stable security definer set search_path = public as $$
declare tz constant text := 'Asia/Kolkata'; r jsonb;
begin
  if not public.is_admin() then raise exception 'Not allowed'; end if;
  select jsonb_build_object(
   'today',(select count(distinct visitor) from public.visits where created_at >= (date_trunc('day', now() at time zone tz) at time zone tz)),
   'visitors',(select count(distinct visitor) from public.visits),
   'views',(select count(*) from public.visits),
   'days',coalesce((select jsonb_agg(jsonb_build_object('name',d,'n',n) order by d desc) from (select to_char(created_at at time zone tz,'YYYY-MM-DD') d, count(distinct visitor) n from public.visits group by 1 order by 1 desc limit 30) x),'[]'::jsonb),
   'countries',coalesce((select jsonb_agg(jsonb_build_object('name',c,'n',n) order by n desc) from (select coalesce(country,'Unknown') c, count(distinct visitor) n from public.visits group by 1 order by 2 desc limit 15) x),'[]'::jsonb),
   'places',coalesce((select jsonb_agg(jsonb_build_object('name',c,'n',n) order by n desc) from (select coalesce(city,'Unknown') c, count(distinct visitor) n from public.visits group by 1 order by 2 desc limit 15) x),'[]'::jsonb),
   'pages',coalesce((select jsonb_agg(jsonb_build_object('name',c,'n',n) order by n desc) from (select page c, count(*) n from public.visits group by 1 order by 2 desc limit 20) x),'[]'::jsonb)
  ) into r; return r;
end $$;
revoke all on function public.visit_stats() from public, anon;
grant execute on function public.visit_stats() to authenticated;

-- access rules: visitors read PUBLISHED content only; administrators change everything
alter table public.admins enable row level security;
alter table public.folders enable row level security;
alter table public.items enable row level security;
alter table public.page_content enable row level security;
alter table public.settings enable row level security;
alter table public.visits enable row level security;
grant usage on schema public to anon, authenticated;
grant select on public.folders, public.items, public.page_content, public.settings to anon;
grant select, insert, update, delete on public.folders, public.items, public.page_content, public.settings, public.admins to authenticated;
grant select on public.visits to authenticated;

drop policy if exists "admins read" on public.admins; drop policy if exists "admins owner write" on public.admins;
create policy "admins read" on public.admins for select to authenticated using (user_id = auth.uid() or public.is_owner());
create policy "admins owner write" on public.admins for all to authenticated using (public.is_owner()) with check (public.is_owner());
drop policy if exists "folders public read" on public.folders; drop policy if exists "folders admin all" on public.folders;
create policy "folders public read" on public.folders for select to anon, authenticated using (published);
create policy "folders admin all" on public.folders for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "items public read" on public.items; drop policy if exists "items admin all" on public.items;
create policy "items public read" on public.items for select to anon, authenticated using (published);
create policy "items admin all" on public.items for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "page_content public read" on public.page_content; drop policy if exists "page_content admin all" on public.page_content;
create policy "page_content public read" on public.page_content for select to anon, authenticated using (status = 'published');
create policy "page_content admin all" on public.page_content for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "settings public read" on public.settings; drop policy if exists "settings admin all" on public.settings;
create policy "settings public read" on public.settings for select to anon, authenticated using (key = 'visit');
create policy "settings admin all" on public.settings for all to authenticated using (public.is_admin()) with check (public.is_admin());
drop policy if exists "visits admin read" on public.visits;
create policy "visits admin read" on public.visits for select to authenticated using (public.is_admin());

-- image / video storage (public to read, administrators only to change)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('media','media',true,52428800,array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','application/pdf'])
on conflict (id) do update set public = true, file_size_limit = 52428800,
  allowed_mime_types = array['image/jpeg','image/png','image/webp','image/gif','video/mp4','video/webm','application/pdf'];
drop policy if exists "media admin read" on storage.objects; drop policy if exists "media admin insert" on storage.objects;
drop policy if exists "media admin update" on storage.objects; drop policy if exists "media admin delete" on storage.objects;
create policy "media admin read" on storage.objects for select to authenticated using (bucket_id = 'media' and public.is_admin());
create policy "media admin insert" on storage.objects for insert to authenticated with check (bucket_id = 'media' and public.is_admin());
create policy "media admin update" on storage.objects for update to authenticated using (bucket_id = 'media' and public.is_admin()) with check (bucket_id = 'media' and public.is_admin());
create policy "media admin delete" on storage.objects for delete to authenticated using (bucket_id = 'media' and public.is_admin());
