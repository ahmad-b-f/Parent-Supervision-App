-- 0002_pairing_and_links.sql
-- Pairing codes, parent-child links, rate-limiting attempts, RLS policies, and RPCs.

create extension if not exists pgcrypto with schema extensions;

create table if not exists public.pairing_codes (
  code text primary key,
  parent_id uuid not null references public.profiles(id) on delete cascade,
  expires_at timestamptz not null,
  used_at timestamptz
);

create table if not exists public.links (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid not null constraint links_parent_id_fkey references public.profiles(id) on delete cascade,
  child_id uuid not null unique constraint links_child_id_fkey references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);

create index if not exists links_parent_id_idx on public.links(parent_id);

create table if not exists public.pairing_attempts (
  id bigserial primary key,
  child_id uuid not null references public.profiles(id) on delete cascade,
  attempted_at timestamptz not null default now()
);

create index if not exists pairing_attempts_child_time_idx
  on public.pairing_attempts(child_id, attempted_at desc);

create table if not exists public.pairing_code_log (
  id bigserial primary key,
  parent_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now()
);

create index if not exists pairing_code_log_parent_time_idx
  on public.pairing_code_log(parent_id, created_at desc);

alter table public.pairing_codes enable row level security;
alter table public.links enable row level security;
alter table public.pairing_attempts enable row level security;
alter table public.pairing_code_log enable row level security;

revoke all on public.pairing_codes from anon, authenticated;
revoke all on public.pairing_attempts from anon, authenticated;
revoke all on public.pairing_code_log from anon, authenticated;
revoke all on public.links from anon, authenticated;
grant select on public.links to authenticated;

drop policy if exists "Users can select own links" on public.links;
create policy "Users can select own links"
  on public.links
  for select
  to authenticated
  using (auth.uid() = parent_id or auth.uid() = child_id);

drop policy if exists "Users can select linked profiles" on public.profiles;
create policy "Users can select linked profiles"
  on public.profiles
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.links l
      where (l.parent_id = auth.uid() and l.child_id = public.profiles.id)
         or (l.child_id = auth.uid() and l.parent_id = public.profiles.id)
    )
  );

create or replace function public.is_parent_of(child uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.links l
    where l.parent_id = auth.uid()
      and l.child_id = child
  );
$$;

revoke all on function public.is_parent_of(uuid) from public, anon;
grant execute on function public.is_parent_of(uuid) to authenticated;

create or replace function public.create_pairing_code()
returns table(code text, expires_at timestamptz)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid;
  v_alphabet constant text := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_code text;
  v_expires timestamptz;
  v_bytes bytea;
  v_recent_count integer;
  v_attempt integer := 0;
  v_inserted boolean := false;
  i integer;
begin
  v_uid := auth.uid();
  if v_uid is null or not exists (
    select 1 from public.profiles p
    where p.id = v_uid and p.role = 'parent'
  ) then
    raise exception 'not_a_parent';
  end if;

  delete from public.pairing_code_log l
  where l.parent_id = v_uid
    and l.created_at < now() - interval '1 hour';

  select count(*) into v_recent_count
  from public.pairing_code_log l
  where l.parent_id = v_uid;

  if v_recent_count >= 10 then
    raise exception 'too_many_attempts';
  end if;

  delete from public.pairing_codes pc
  where pc.parent_id = v_uid
    and pc.used_at is null;

  v_expires := now() + interval '15 minutes';

  while v_attempt < 10 and not v_inserted loop
    v_attempt := v_attempt + 1;
    v_bytes := extensions.gen_random_bytes(6);
    v_code := '';
    for i in 0..5 loop
      v_code := v_code || substr(v_alphabet, (get_byte(v_bytes, i) % 32) + 1, 1);
    end loop;

    begin
      insert into public.pairing_codes (code, parent_id, expires_at)
      values (v_code, v_uid, v_expires);
      v_inserted := true;
    exception when unique_violation then
      v_inserted := false;
    end;
  end loop;

  if not v_inserted then
    raise exception 'code_generation_failed';
  end if;

  insert into public.pairing_code_log (parent_id) values (v_uid);

  return query select v_code, v_expires;
end;
$$;

revoke all on function public.create_pairing_code() from public, anon;
grant execute on function public.create_pairing_code() to authenticated;

create or replace function public.claim_pairing_code(p_code text)
returns table(ok boolean, error_code text, parent_id uuid, parent_name text)
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid;
  v_clean text;
  v_recent_fails integer;
  v_row record;
  v_parent_name text;
begin
  v_uid := auth.uid();
  if v_uid is null or not exists (
    select 1 from public.profiles p
    where p.id = v_uid and p.role = 'child'
  ) then
    return query select false, 'not_a_child'::text, null::uuid, null::text;
    return;
  end if;

  if exists (select 1 from public.links l where l.child_id = v_uid) then
    insert into public.pairing_attempts (child_id) values (v_uid);
    return query select false, 'already_linked'::text, null::uuid, null::text;
    return;
  end if;

  select count(*) into v_recent_fails
  from public.pairing_attempts a
  where a.child_id = v_uid
    and a.attempted_at >= now() - interval '15 minutes';

  if v_recent_fails >= 5 then
    return query select false, 'too_many_attempts'::text, null::uuid, null::text;
    return;
  end if;

  v_clean := upper(trim(coalesce(p_code, '')));

  select pc.code, pc.parent_id, pc.expires_at, pc.used_at
  into v_row
  from public.pairing_codes pc
  where pc.code = v_clean
  for update;

  if not found then
    insert into public.pairing_attempts (child_id) values (v_uid);
    return query select false, 'invalid_code'::text, null::uuid, null::text;
    return;
  end if;

  if v_row.used_at is not null then
    insert into public.pairing_attempts (child_id) values (v_uid);
    return query select false, 'used_code'::text, null::uuid, null::text;
    return;
  end if;

  if v_row.expires_at <= now() then
    insert into public.pairing_attempts (child_id) values (v_uid);
    return query select false, 'expired_code'::text, null::uuid, null::text;
    return;
  end if;

  begin
    insert into public.links (parent_id, child_id)
    values (v_row.parent_id, v_uid);
  exception when unique_violation then
    insert into public.pairing_attempts (child_id) values (v_uid);
    return query select false, 'already_linked'::text, null::uuid, null::text;
    return;
  end;

  update public.pairing_codes pc
  set used_at = now()
  where pc.code = v_clean;

  select pr.full_name into v_parent_name
  from public.profiles pr
  where pr.id = v_row.parent_id;

  return query select true, null::text, v_row.parent_id, coalesce(v_parent_name, '');
end;
$$;

revoke all on function public.claim_pairing_code(text) from public, anon;
grant execute on function public.claim_pairing_code(text) to authenticated;

do $$
begin
  if not exists (
    select 1
    from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'links'
  ) then
    alter publication supabase_realtime add table public.links;
  end if;
end;
$$;
