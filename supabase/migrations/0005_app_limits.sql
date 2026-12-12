-- 0005_app_limits.sql
-- Creates app_limits table, updated_at trigger, RLS policies, and realtime publication.

create table if not exists public.app_limits (
  child_id uuid not null references public.profiles(id) on delete cascade,
  package text not null check (
    char_length(trim(package)) > 0
    and package <> 'com.safescreen.safescreen'
  ),
  daily_minutes integer not null check (daily_minutes >= 0 and daily_minutes <= 1440),
  days smallint[] not null check (
    coalesce(array_length(days, 1), 0) >= 1
    and array_position(days, null) is null
    and days <@ array[1, 2, 3, 4, 5, 6, 7]::smallint[]
  ),
  enabled boolean not null default true,
  updated_at timestamptz not null default now(),
  primary key (child_id, package)
);

create or replace function public.set_app_limits_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists app_limits_set_updated_at on public.app_limits;
create trigger app_limits_set_updated_at
  before update on public.app_limits
  for each row
  execute function public.set_app_limits_updated_at();

alter table public.app_limits enable row level security;

revoke all on public.app_limits from anon, authenticated;
grant select, insert, update, delete on public.app_limits to authenticated;

drop policy if exists "Parent selects linked app limits" on public.app_limits;
create policy "Parent selects linked app limits"
  on public.app_limits for select to authenticated
  using (public.is_parent_of(child_id));

drop policy if exists "Parent inserts linked app limits" on public.app_limits;
create policy "Parent inserts linked app limits"
  on public.app_limits for insert to authenticated
  with check (public.is_parent_of(child_id));

drop policy if exists "Parent updates linked app limits" on public.app_limits;
create policy "Parent updates linked app limits"
  on public.app_limits for update to authenticated
  using (public.is_parent_of(child_id))
  with check (public.is_parent_of(child_id));

drop policy if exists "Parent deletes linked app limits" on public.app_limits;
create policy "Parent deletes linked app limits"
  on public.app_limits for delete to authenticated
  using (public.is_parent_of(child_id));

drop policy if exists "Child selects own app limits" on public.app_limits;
create policy "Child selects own app limits"
  on public.app_limits for select to authenticated
  using (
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

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'app_limits'
  ) then
    alter publication supabase_realtime add table public.app_limits;
  end if;
end;
$$;
