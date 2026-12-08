-- =====================================================================
-- Huishoudboekje · database-inrichting voor Supabase
-- Plak dit hele script in Supabase → SQL Editor → New query → Run.
-- VERVANG EERST de twee e-mailadressen hieronder (stap 2).
-- =====================================================================

-- 1. Het boekje: één rij met alle gegevens als JSON
create table if not exists public.boekje (
  id          int primary key default 1 check (id = 1),
  data        jsonb not null default '{}'::jsonb,
  version     int not null default 0,
  updated_at  timestamptz not null default now(),
  updated_by  text
);
insert into public.boekje (id) values (1) on conflict do nothing;

-- 2. Wie mag erbij: alleen deze e-mailadressen
create table if not exists public.leden (email text primary key);
insert into public.leden (email) values
  ('jouw-email@voorbeeld.nl'),
  ('email-van-je-vrouw@voorbeeld.nl')
on conflict do nothing;

create or replace function public.is_lid()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.leden
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;
revoke execute on function public.is_lid() from public, anon;
grant execute on function public.is_lid() to authenticated;

-- 3. Afscherming (Row Level Security)
alter table public.boekje enable row level security;
alter table public.leden  enable row level security;   -- geen policies = niet via de app te lezen

drop policy if exists "leden lezen"   on public.boekje;
drop policy if exists "leden wijzigen" on public.boekje;
create policy "leden lezen"    on public.boekje for select to authenticated using (public.is_lid());
create policy "leden wijzigen" on public.boekje for update to authenticated using (public.is_lid()) with check (public.is_lid());

revoke all on public.boekje from anon;
revoke all on public.leden  from anon, authenticated;
revoke insert, delete, truncate on public.boekje from authenticated;
grant select, update on public.boekje to authenticated;

-- 4. Versienummer en "wie/wanneer" bij elke wijziging (beschermt tegen gelijktijdig overschrijven)
create table if not exists public.boekje_historie (
  version     int primary key,
  data        jsonb not null,
  updated_at  timestamptz not null,
  updated_by  text
);
alter table public.boekje_historie enable row level security;   -- alleen via het Supabase-dashboard te zien
revoke all on public.boekje_historie from anon, authenticated;

create or replace function public.boekje_stempel()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  new.id         := 1;
  new.version    := old.version + 1;
  new.updated_at := now();
  new.updated_by := coalesce(auth.jwt() ->> 'email', 'dashboard');
  insert into public.boekje_historie (version, data, updated_at, updated_by)
  values (new.version, new.data, new.updated_at, new.updated_by)
  on conflict (version) do nothing;
  delete from public.boekje_historie where version < new.version - 500;   -- laatste 500 versies bewaren
  return new;
end;
$$;
revoke execute on function public.boekje_stempel() from public, anon, authenticated;

drop trigger if exists boekje_stempel on public.boekje;
create trigger boekje_stempel before update on public.boekje
for each row execute function public.boekje_stempel();

-- 5. Klein "ping"-functietje zodat de gratis database niet in slaap valt (zie GitHub Action)
create or replace function public.ping()
returns int language sql stable set search_path = ''
as $$ select 1 $$;
grant execute on function public.ping() to anon;

-- Controle: dit moet 1 rij tonen met version 0
select id, version, updated_at from public.boekje;
