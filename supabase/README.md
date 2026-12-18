# Supabase Database & Migrations

## Applying Migrations

You can apply migrations using either the Supabase Dashboard or the Supabase CLI:

### Option 1: Supabase Dashboard (SQL Editor)
1. Open your Supabase project dashboard.
2. In the left navigation, click on the **SQL Editor**.
3. Run the migration files in order:
   - `supabase/migrations/0001_profiles_and_roles.sql`
   - `supabase/migrations/0002_pairing_and_links.sql`
   - `supabase/migrations/0003_devices_apps_usage.sql`
   - `supabase/migrations/0004_location_points.sql`
   - `supabase/migrations/0005_app_limits.sql`
   - `supabase/migrations/0006_events.sql`
4. Click **Run** to execute each migration.

### Option 2: Supabase CLI
If using the Supabase CLI linked to your project:
```bash
supabase db push
```

## Migrations Overview

- **0001_profiles_and_roles.sql**: Creates `public.profiles`, locks down role updates via column privileges, and installs the `handle_new_user()` trigger on `auth.users`.
- **0002_pairing_and_links.sql**: Creates `public.pairing_codes`, `public.links`, `public.pairing_attempts`, and `public.pairing_code_log`, adds linked profile read policies, enables Realtime on `links`, and defines three RPCs:
  - `create_pairing_code()`: Parent-only RPC that clears unused codes, enforces a 10-codes/hour limit, and generates a 6-character code valid for 15 minutes using `pgcrypto`.
  - `claim_pairing_code(p_code)`: Child-only transactional RPC that locks the code row, checks 5-attempt/15-minute rate limiting, validates code state, creates the `links` row, marks the code used, and returns `(ok, error_code, parent_id, parent_name)`.
  - `is_parent_of(child)`: `security definer` helper used by RLS policies to check whether `auth.uid()` is linked as parent of `child`.
- **0003_devices_apps_usage.sql**: Creates `public.child_devices`, `public.installed_apps`, `public.usage_daily`, and `public.screen_stats_daily` with check constraints, `(child_id, day)` indexes, strict linked-child-write / linked-parent-read RLS, and Realtime on `child_devices`.
- **0004_location_points.sql**: Creates `public.location_points` with coordinate and accuracy checks, `(child_id, recorded_at desc)` index, and RLS (linked child insert own rows, linked parent select, no client update/delete).
- **0005_app_limits.sql**: Creates `public.app_limits` (`daily_minutes` 0..1440, non-empty `days` 1..7, SafeScreen excluded), `updated_at` trigger, RLS (linked parent read/write/delete, linked child select only), and Realtime on `app_limits`.
- **0006_events.sql**: Creates `public.events` (`type` check, `<2000` byte payload check, unique `(child_id, dedupe_key)`), `(child_id, created_at desc)` index, RLS (linked child insert only, linked parent select only, no update/delete), and Realtime on `events`.

## Manual Retention Cleanup (until M10)

Scheduled retention cleanup runs starting in M10. Until then, you can prune location history older than 7 days manually in the Supabase SQL Editor:
```sql
delete from public.location_points where recorded_at < now() - interval '7 days';
```

## Configuration & Keys

1. In the Supabase Dashboard, go to **Project Settings** > **API**.
2. Copy the **Project URL** and the **anon / public key** (`publishableKey`).
3. Paste these into your local `env.json`:
   ```json
   {
     "SUPABASE_URL": "https://your-project-id.supabase.co",
     "SUPABASE_ANON_KEY": "your-anon-key"
   }
   ```
4. **Security Notice**: Never use or paste the `service_role` key in the client app or commit it to git. The service role key bypasses Row Level Security and must only be stored in secure backend environments (such as Supabase Edge Function secrets).

## Email Confirmation Setting (Development)

During development, you may want to disable email confirmation so you can test sign-in immediately:
1. In the Supabase Dashboard, navigate to **Authentication** > **Providers** > **Email**.
2. Toggle off **Confirm email**.
3. Click **Save**.

SafeScreen is designed to handle both scenarios:
- If email confirmation is ON, after sign up the app displays a "Check your email" screen.
- If email confirmation is OFF, the session is established immediately upon sign up and the app redirects to the role dashboard.

## Development scripts

These scripts are run manually in the Supabase **SQL Editor** (they are not migrations):

- `supabase/dev/disable_pairing_limits.sql`: Temporarily removes the 10-codes/hour parent cap in `create_pairing_code()`, removes the 5-failed-attempts/15-minute lockout in `claim_pairing_code()`, and clears `public.pairing_attempts`.
- `supabase/dev/restore_pairing_limits.sql`: Restores `create_pairing_code()` and `claim_pairing_code()` to their exact secure definitions from `0002_pairing_and_links.sql`.

**Warning:** Always run `supabase/dev/restore_pairing_limits.sql` in the Supabase SQL Editor before the final demo or submission.
