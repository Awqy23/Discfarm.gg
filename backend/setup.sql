-- DiscFarm standalone backend setup. Run in a NEW dedicated project.
begin;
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
