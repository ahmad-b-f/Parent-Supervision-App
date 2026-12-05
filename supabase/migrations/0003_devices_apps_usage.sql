-- 0003_devices_apps_usage.sql
-- Creates child_devices, installed_apps, usage_daily, screen_stats_daily, indexes, RLS, and realtime.

create table if not exists public.child_devices (
  child_id uuid primary key references public.profiles(id) on delete cascade,
  device_name text,
  android_version text,
  battery integer check (battery is null or (battery >= 0 and battery <= 100)),
  last_seen timestamptz,
  current_package text,
  current_app_name text,
  current_app_since timestamptz,
  lat double precision,
  lng double precision,
  accuracy double precision check (accuracy is null or accuracy >= 0),
  loc_at timestamptz,
  consent_at timestamptz
);

create table if not exists public.installed_apps (
  child_id uuid not null references public.profiles(id) on delete cascade,
  package text not null,
  app_name text not null,
  is_system boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (child_id, package)
);

create table if not exists public.usage_daily (
  child_id uuid not null references public.profiles(id) on delete cascade,
  day date not null,
  package text not null,
  seconds integer not null check (seconds >= 0 and seconds <= 86400),
  opens integer not null default 0 check (opens >= 0),
  primary key (child_id, day, package)
);

create index if not exists usage_daily_child_day_idx
  on public.usage_daily(child_id, day);

create table if not exists public.screen_stats_daily (
  child_id uuid not null references public.profiles(id) on delete cascade,
  day date not null,
  total_seconds integer not null check (total_seconds >= 0 and total_seconds <= 86400),
  unlocks integer not null default 0 check (unlocks >= 0),
  primary key (child_id, day)
);

create index if not exists screen_stats_daily_child_day_idx
  on public.screen_stats_daily(child_id, day);

alter table public.child_devices enable row level security;
alter table public.installed_apps enable row level security;
alter table public.usage_daily enable row level security;
alter table public.screen_stats_daily enable row level security;

revoke all on public.child_devices from anon, authenticated;
revoke all on public.installed_apps from anon, authenticated;
revoke all on public.usage_daily from anon, authenticated;
revoke all on public.screen_stats_daily from anon, authenticated;

grant select, insert, update on public.child_devices to authenticated;
grant select, insert, update, delete on public.installed_apps to authenticated;
grant select, insert, update on public.usage_daily to authenticated;
grant select, insert, update on public.screen_stats_daily to authenticated;

-- child_devices policies
drop policy if exists "Child selects own device" on public.child_devices;
create policy "Child selects own device"
  on public.child_devices for select to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child inserts own device" on public.child_devices;
create policy "Child inserts own device"
  on public.child_devices for insert to authenticated
  with check (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child updates own device" on public.child_devices;
create policy "Child updates own device"
  on public.child_devices for update to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  )
  with check (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Parent selects linked child devices" on public.child_devices;
create policy "Parent selects linked child devices"
  on public.child_devices for select to authenticated
  using (public.is_parent_of(child_id));

-- installed_apps policies
drop policy if exists "Child selects own installed apps" on public.installed_apps;
create policy "Child selects own installed apps"
  on public.installed_apps for select to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child inserts own installed apps" on public.installed_apps;
create policy "Child inserts own installed apps"
  on public.installed_apps for insert to authenticated
  with check (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child updates own installed apps" on public.installed_apps;
create policy "Child updates own installed apps"
  on public.installed_apps for update to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  )
  with check (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child deletes own installed apps" on public.installed_apps;
create policy "Child deletes own installed apps"
  on public.installed_apps for delete to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Parent selects linked installed apps" on public.installed_apps;
create policy "Parent selects linked installed apps"
  on public.installed_apps for select to authenticated
  using (public.is_parent_of(child_id));

-- usage_daily policies
drop policy if exists "Child selects own usage daily" on public.usage_daily;
create policy "Child selects own usage daily"
  on public.usage_daily for select to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child inserts own usage daily" on public.usage_daily;
create policy "Child inserts own usage daily"
  on public.usage_daily for insert to authenticated
  with check (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child updates own usage daily" on public.usage_daily;
create policy "Child updates own usage daily"
  on public.usage_daily for update to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  )
  with check (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Parent selects linked usage daily" on public.usage_daily;
create policy "Parent selects linked usage daily"
  on public.usage_daily for select to authenticated
  using (public.is_parent_of(child_id));

-- screen_stats_daily policies
drop policy if exists "Child selects own screen stats daily" on public.screen_stats_daily;
create policy "Child selects own screen stats daily"
  on public.screen_stats_daily for select to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child inserts own screen stats daily" on public.screen_stats_daily;
create policy "Child inserts own screen stats daily"
  on public.screen_stats_daily for insert to authenticated
  with check (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Child updates own screen stats daily" on public.screen_stats_daily;
create policy "Child updates own screen stats daily"
  on public.screen_stats_daily for update to authenticated
  using (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  )
  with check (
    auth.uid() = child_id
    and exists (select 1 from public.profiles p where p.id = auth.uid() and p.role = 'child')
    and exists (select 1 from public.links l where l.child_id = auth.uid())
  );

drop policy if exists "Parent selects linked screen stats daily" on public.screen_stats_daily;
create policy "Parent selects linked screen stats daily"
  on public.screen_stats_daily for select to authenticated
  using (public.is_parent_of(child_id));

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'child_devices'
  ) then
    alter publication supabase_realtime add table public.child_devices;
  end if;
end;
$$;
