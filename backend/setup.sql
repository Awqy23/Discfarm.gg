-- DiscFarm standalone backend setup. Run in a NEW dedicated project.
begin;
-- This is for a dedicated DiscFarm project, not a shared Auth database.
create schema if not exists discfarm_private;
revoke all on schema discfarm_private from public, anon, authenticated;
create function discfarm_private.guard_login_alias() returns trigger
language plpgsql set search_path = '' as $
begin
  if tg_op = 'UPDATE' then
    if new.email is distinct from old.email then
      raise exception 'DiscFarm login names are immutable';
    end if;
  end if;
  if new.email is null or new.email !~ '^[a-z0-9_]{3,16}@login[.]discfarm[.]invalidcreate table public.discfarm_profiles (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references auth.users(id) on delete cascade,
  username text not null check (username ~ '^[A-Za-z0-9_]{3,16}$'),
  username_key text generated always as (lower(username)) stored unique,
  serial bigint generated always as identity unique,
  created_at timestamptz not null default now(),
  design jsonb not null default '{}'::jsonb check (jsonb_typeof(design)='object' and octet_length(design::text)<=24000)
);
alter table public.discfarm_profiles enable row level security;
revoke all on public.discfarm_profiles from public, anon, authenticated;
grant select (id,username,username_key,serial,created_at,design) on public.discfarm_profiles to anon,authenticated;
grant select (owner_id) on public.discfarm_profiles to authenticated;
grant insert (owner_id,username,design), update (design) on public.discfarm_profiles to authenticated;
grant usage on sequence public.discfarm_profiles_serial_seq to authenticated;
create policy "Public can read claimed profiles" on public.discfarm_profiles for select to anon, authenticated using (true);
create policy "Only signed-in owners can claim one name" on public.discfarm_profiles for insert to authenticated with check ((select auth.uid())=owner_id and coalesce((select (auth.jwt()->>'is_anonymous')::boolean),false)=false and lower(coalesce((select auth.jwt()->>'email'),'')) = lower(username) || '@login.discfarm.invalid');
create policy "Only owners can update their design" on public.discfarm_profiles for update to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
-- No client UPDATE permission on username, owner, serial or created_at, and no client DELETE.
-- No user-writable counters or official badge fields.
commit;
 then
    raise exception 'DiscFarm requires an internal username alias';
  end if;
  return new;
end;
$;
revoke all on function discfarm_private.guard_login_alias() from public, anon, authenticated;
create trigger discfarm_guard_login_alias before insert or update of email on auth.users
for each row execute function discfarm_private.guard_login_alias();
create table public.discfarm_profiles (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references auth.users(id) on delete cascade,
  username text not null check (username ~ '^[A-Za-z0-9_]{3,16}$'),
  username_key text generated always as (lower(username)) stored unique,
  serial bigint generated always as identity unique,
  created_at timestamptz not null default now(),
  design jsonb not null default '{}'::jsonb check (jsonb_typeof(design)='object' and octet_length(design::text)<=24000)
);
alter table public.discfarm_profiles enable row level security;
revoke all on public.discfarm_profiles from public, anon, authenticated;
grant select (id,username,username_key,serial,created_at,design) on public.discfarm_profiles to anon,authenticated;
grant select (owner_id) on public.discfarm_profiles to authenticated;
grant insert (owner_id,username,design), update (design) on public.discfarm_profiles to authenticated;
grant usage on sequence public.discfarm_profiles_serial_seq to authenticated;
create policy "Public can read claimed profiles" on public.discfarm_profiles for select to anon, authenticated using (true);
create policy "Only signed-in owners can claim one name" on public.discfarm_profiles for insert to authenticated with check ((select auth.uid())=owner_id and coalesce((select (auth.jwt()->>'is_anonymous')::boolean),false)=false);
create policy "Only owners can update their design" on public.discfarm_profiles for update to authenticated using ((select auth.uid())=owner_id) with check ((select auth.uid())=owner_id);
-- No client UPDATE permission on username, owner, serial or created_at, and no client DELETE.
-- No user-writable counters or official badge fields.
commit;
