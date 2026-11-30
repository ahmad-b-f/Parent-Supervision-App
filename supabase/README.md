# Supabase Database & Migrations

## Applying Migrations

You can apply migrations using either the Supabase Dashboard or the Supabase CLI:

### Option 1: Supabase Dashboard (SQL Editor)
1. Open your Supabase project dashboard.
2. In the left navigation, click on the **SQL Editor**.
3. Open or copy the contents of `supabase/migrations/0001_profiles_and_roles.sql`.
4. Click **Run** to execute the migration.

### Option 2: Supabase CLI
If using the Supabase CLI linked to your project:
```bash
supabase db push
```

## Configuration & Keys

1. In the Supabase Dashboard, go to **Project Settings** > **API**.
2. Copy the **Project URL** and the **anon / public key** (`publishableKey`).
3. Paste these into your local `env.json`:
   ```json
   {
     "SUPABASE_URL": "https://your-project-id.supabase.co",
     "SUPABASE_ANON_KEY": "your-anon-key",
     "GOOGLE_MAPS_API_KEY": ""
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
