-- 0004_location_points.sql
-- Creates location_points history table, index, and linked-child/parent RLS policies.

create table if not exists public.location_points (
  id bigint generated always as identity primary key,
  child_id uuid not null references public.profiles(id) on delete cascade,
  lat double precision not null check (lat >= -90 and lat <= 90),
  lng double precision not null check (lng >= -180 and lng <= 180),
  accuracy real check (accuracy is null or accuracy >= 0),
  recorded_at timestamptz not null
);

create index if not exists location_points_child_recorded_idx
  on public.location_points(child_id, recorded_at desc);

alter table public.location_points enable row level security;

revoke all on public.location_points from anon, authenticated;
grant select, insert on public.location_points to authenticated;

drop policy if exists "Child inserts own location points" on public.location_points;
create policy "Child inserts own location points"
  on public.location_points for insert to authenticated
  with check (
    auth.uid() = child_id
    and exists (
      select 1 from public.profiles p
      where p.id = auth.uid() and p.role = 'child'
    )
    and exists (
      select 1 from public.links l
      where l.child_id = auth.uid()
    )
  );

drop policy if exists "Parent selects linked location points" on public.location_points;
create policy "Parent selects linked location points"
  on public.location_points for select to authenticated
  using (public.is_parent_of(child_id));
