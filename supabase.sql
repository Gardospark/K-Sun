-- K-Sun: training condiviso anonimo. Incolla tutto in Supabase > SQL Editor > Run.
create table if not exists public.ksun_readings(
 id bigserial primary key, cid text unique not null,
 src text not null check (src in ('sun','sky','comb')),
 r real not null check (r between -300 and 300),
 alt real check (alt between -10 and 90),
 cl real check (cl between 0 and 1),
 d date,
 mi smallint check (mi between 0 and 1439),
 lat smallint check (lat between -90 and 90),
 lon smallint check (lon between -180 and 180),
 el smallint check (el between -500 and 9000),
 ts timestamptz not null default now());
alter table public.ksun_readings enable row level security;  -- nessuna policy: l'accesso diretto alla tabella è chiuso
create or replace function public.ksun_add(p_cid text,p_src text,p_r real,p_alt real,p_cl real,p_d date,p_mi int,p_lat int,p_lon int,p_el int)
returns void language sql security definer set search_path=public as
$$ insert into ksun_readings(cid,src,r,alt,cl,d,mi,lat,lon,el) values(left(p_cid,40),p_src,p_r,p_alt,p_cl,p_d,p_mi,p_lat,p_lon,p_el) on conflict(cid) do nothing $$;
create or replace function public.ksun_samples()
returns table(cid text,src text,r real,alt real,cl real,d date,mi smallint,lat smallint,lon smallint,el smallint,ts timestamptz) language sql security definer set search_path=public as
$$ select cid,src,r,alt,cl,d,mi,lat,lon,el,ts from ksun_readings order by ts desc limit 3000 $$;
create or replace function public.ksun_count() returns bigint language sql security definer set search_path=public as
$$ select count(*) from ksun_readings $$;
grant execute on function public.ksun_add(text,text,real,real,real,date,int,int,int,int), public.ksun_samples(), public.ksun_count() to anon;
