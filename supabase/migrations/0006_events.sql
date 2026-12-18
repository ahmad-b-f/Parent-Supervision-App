-- 0006_events.sql
-- Creates events table, constraints, index, RLS policies, and realtime publication.

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  child_id uuid not null references public.profiles(id) on delete cascade,
  type text not null check (
    type in ('limit_reached', 'app_installed', 'permission_revoked', 'offline')
  ),
  payload jsonb not null default '{}'::jsonb check (
    octet_length(payload::text) < 2000
  ),
  dedupe_key text,
  created_at timestamptz not null default now(),
  unique (child_id, dedupe_key)
);

create index if not exists events_child_created_idx
  on public.events(child_id, created_at desc);

alter table public.events enable row level security;

revoke all on public.events from anon, authenticated;
grant select, insert on public.events to authenticated;

drop policy if exists "Child inserts own events" on public.events;
create policy "Child inserts own events"
  on public.events for insert to authenticated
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

drop policy if exists "Parent selects linked events" on public.events;
create policy "Parent selects linked events"
  on public.events for select to authenticated
  using (public.is_parent_of(child_id));

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'events'
  ) then
    alter publication supabase_realtime add table public.events;
  end if;
end;
$$;
