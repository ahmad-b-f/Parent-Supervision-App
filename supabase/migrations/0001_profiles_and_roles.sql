-- 0001_profiles_and_roles.sql
-- Creates public.profiles table, RLS policies, column grants, and handle_new_user trigger.

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('parent', 'child')),
  full_name text not null check (char_length(trim(full_name)) between 2 and 60),
  created_at timestamptz not null default now()
);

-- Enable Row Level Security
alter table public.profiles enable row level security;

-- Drop existing policies if re-running
drop policy if exists "Users can select own profile" on public.profiles;
drop policy if exists "Users can update own profile name" on public.profiles;

-- RLS: A signed-in user can select only their own row.
create policy "Users can select own profile"
  on public.profiles
  for select
  to authenticated
  using (auth.uid() = id);

-- RLS: Update limited to the user's own row.
create policy "Users can update own profile name"
  on public.profiles
  for update
  to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Column privileges:
-- Revoke all from anon and authenticated
revoke all on public.profiles from anon, authenticated;

-- Grant select and update (full_name) to authenticated
-- Role cannot be updated by clients
grant select, update (full_name) on public.profiles to authenticated;

-- Function to handle new user sign-up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_role text;
  v_full_name text;
begin
  v_role := trim(coalesce(new.raw_user_meta_data->>'role', ''));
  v_full_name := trim(coalesce(new.raw_user_meta_data->>'full_name', ''));

  if v_role not in ('parent', 'child') then
    raise exception 'Invalid role: must be parent or child';
  end if;

  if char_length(v_full_name) < 2 or char_length(v_full_name) > 60 then
    raise exception 'Full name must be between 2 and 60 characters';
  end if;

  insert into public.profiles (id, role, full_name, created_at)
  values (new.id, v_role, v_full_name, now());

  return new;
end;
$$;

-- Trigger on auth.users after insert
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
