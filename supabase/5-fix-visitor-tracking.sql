-- Run once in Supabase -> SQL Editor.  Makes visitor statistics honest.

-- 1) Remove the test data collected so far (localhost / development visits).
--    If you prefer to keep history, comment this line out.
truncate table public.visits restart identity;

-- 2) Store every page under one name ("/index.html" and "/" were counted separately).
create or replace function public.track_visit(p_page text, p_visitor text, p_country text default null, p_city text default null)
returns void language plpgsql security definer set search_path = public as $$
declare pg text := left(coalesce(p_page,''),200);
begin
  if p_visitor is null or length(p_visitor) not between 8 and 64 or pg = '' then return; end if;
  pg := regexp_replace(pg, '/index\.html$', '/');
  if length(pg) > 1 then pg := regexp_replace(pg, '/+$', ''); end if;
  if pg !~ '^/[A-Za-z0-9._~/-]*$' then return; end if;               -- ignore junk paths
  if exists (select 1 from public.visits where visitor = p_visitor and page = pg and created_at > now() - interval '30 minutes') then return; end if;
  insert into public.visits (visitor, page, country, city)
  values (p_visitor, pg, nullif(upper(left(p_country,2)),''), nullif(left(p_city,80),''));
end $$;
grant execute on function public.track_visit(text,text,text,text) to anon, authenticated;

-- 3) Statistics: each visitor is counted ONCE per country / city (their latest known place).
create or replace function public.visit_stats() returns jsonb language plpgsql stable security definer set search_path = public as $$
declare tz constant text := 'Asia/Kolkata'; r jsonb;
begin
  if not public.is_admin() then raise exception 'Not allowed'; end if;
  with last_place as (
    select distinct on (visitor) visitor, country, city from public.visits
    order by visitor, (country is not null) desc, created_at desc)
  select jsonb_build_object(
   'today',(select count(distinct visitor) from public.visits where created_at >= (date_trunc('day', now() at time zone tz) at time zone tz)),
   'visitors',(select count(distinct visitor) from public.visits),
   'views',(select count(*) from public.visits),
   'days',coalesce((select jsonb_agg(jsonb_build_object('name',d,'n',n) order by d desc) from (select to_char(created_at at time zone tz,'YYYY-MM-DD') d, count(distinct visitor) n from public.visits group by 1 order by 1 desc limit 30) x),'[]'::jsonb),
   'countries',coalesce((select jsonb_agg(jsonb_build_object('name',c,'n',n) order by n desc) from (select coalesce(country,'Unknown') c, count(*) n from last_place group by 1 order by 2 desc limit 15) x),'[]'::jsonb),
   'places',coalesce((select jsonb_agg(jsonb_build_object('name',c,'n',n) order by n desc) from (select coalesce(city,'Unknown') c, count(*) n from last_place group by 1 order by 2 desc limit 15) x),'[]'::jsonb),
   'pages',coalesce((select jsonb_agg(jsonb_build_object('name',c,'n',n) order by n desc) from (select page c, count(*) n from public.visits group by 1 order by 2 desc limit 20) x),'[]'::jsonb)
  ) into r; return r;
end $$;
revoke all on function public.visit_stats() from public, anon;
grant execute on function public.visit_stats() to authenticated;
