-- Kalorie: kroky a aktivní kcal ze Zkratek (Apple Zdraví)
-- Spusťte celé najednou v Supabase › SQL Editor. Na konci se ukáže TAJNÝ KÓD.
-- Spuštění znovu vytvoří nový kód (starý přestane platit), data zůstanou.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.health_days (
  day date primary key,
  steps integer,
  active_kcal integer,
  updated_at timestamptz not null default now()
);

create table if not exists public.app_secret (
  id integer primary key default 1 check (id = 1),
  token_hash text not null
);

-- Zapnuté RLS bez jediného pravidla = přímo do tabulek nikdo nesmí.
-- Číst a zapisovat jde jen přes dvě funkce níže, a jen s tajným kódem.
alter table public.health_days enable row level security;
alter table public.app_secret enable row level security;
revoke all on public.health_days from anon, authenticated;
revoke all on public.app_secret from anon, authenticated;

create or replace function public.kalorie_check(p_token text)
returns void language plpgsql security definer set search_path = public, extensions as $$
begin
  if p_token is null or not exists (
    select 1 from public.app_secret
    where token_hash = encode(extensions.digest(p_token, 'sha256'), 'hex')
  ) then
    raise exception 'Neplatný tajný kód' using errcode = '42501';
  end if;
end $$;

create or replace function public.put_health(
  p_token text, p_steps text default null, p_kcal text default null, p_date text default null
) returns json language plpgsql security definer set search_path = public, extensions as $$
declare d date; s integer; k integer;
begin
  perform public.kalorie_check(p_token);
  d := coalesce(nullif(trim(p_date), '')::date, (now() at time zone 'Europe/Prague')::date);
  -- čísla ze Zkratek mohou mít mezery a desetinnou čárku („8 432“, „612,4“)
  s := round(nullif(regexp_replace(replace(coalesce(p_steps, ''), ',', '.'), '[^0-9.]', '', 'g'), '')::numeric);
  k := round(nullif(regexp_replace(replace(coalesce(p_kcal, ''), ',', '.'), '[^0-9.]', '', 'g'), '')::numeric);
  insert into public.health_days (day, steps, active_kcal, updated_at)
  values (d, s, k, now())
  on conflict (day) do update set
    steps = coalesce(excluded.steps, health_days.steps),
    active_kcal = coalesce(excluded.active_kcal, health_days.active_kcal),
    updated_at = now();
  return json_build_object('ok', true, 'day', d, 'steps', s, 'kcal', k);
end $$;

create or replace function public.get_health(p_token text, p_since date default null)
returns table (day date, steps integer, active_kcal integer, updated_at timestamptz)
language plpgsql security definer set search_path = public, extensions as $$
begin
  perform public.kalorie_check(p_token);
  return query
    select h.day, h.steps, h.active_kcal, h.updated_at from public.health_days h
    where h.day >= coalesce(p_since, (now() at time zone 'Europe/Prague')::date - 14)
    order by h.day;
end $$;

revoke all on function public.kalorie_check(text) from public, anon, authenticated;
revoke all on function public.put_health(text, text, text, text) from public;
revoke all on function public.get_health(text, date) from public;
grant execute on function public.put_health(text, text, text, text) to anon;
grant execute on function public.get_health(text, date) to anon;

-- Nový tajný kód: uloží se jen jeho otisk, samotný kód uvidíte jen teď
with t as (select encode(extensions.gen_random_bytes(12), 'hex') as tok),
ins as (
  insert into public.app_secret (id, token_hash)
  select 1, encode(extensions.digest(tok, 'sha256'), 'hex') from t
  on conflict (id) do update set token_hash = excluded.token_hash
)
select tok as tajny_kod from t;
