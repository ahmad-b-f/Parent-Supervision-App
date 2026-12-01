# PROGRESS

| ID | Module | Status |
|---|---|---|
| M0 | Project setup, theme, router, shared widgets, Supabase init, README | needs device test |
| M1 | Authentication and roles | needs device test |
| M2 | Pairing parent and child | needs device test |
| M3 | Child permissions onboarding and background collection | not started |
| M4 | Parent dashboard | not started |
| M5 | Live location and map | not started |
| M6 | Installed apps list and time limits | not started |
| M7 | Lock enforcement and lock screen | not started |
| M8 | Chat | not started |
| M9 | Push notifications and alerts | not started |
| M10 | Settings, tamper alerts, polish, final testing | not started |

## M0

Built: Android-only Flutter project (`com.safescreen.safescreen`, minSdk 26, label SafeScreen, only `INTERNET` permission), packages (`flutter_riverpod`, `go_router`, `supabase_flutter`, `shared_preferences`, `intl`, dev `flutter_lints`), theme tokens, 22 shared widgets, router with `/splash`, `/config-missing`, `/dev/theme` (debug only), Supabase init only when configured, debug theme preview screen, README.

Files added (beyond the listed tree):
- `lib/core/router/config_missing_screen.dart`
- `lib/core/dev/preview_basics.dart`, `preview_components.dart`, `preview_states.dart`
- `lib/features/auth/presentation/screens/splash_screen.dart` (placed where the structure lists it; M1 extends it)
- `AppSize` (sizes, durations) lives in `lib/core/theme/app_space.dart`; `AppText.badge` (10 bold) and `AppColors.transparent` added as tokens for values THEME.md describes but does not name.

How to run: put the five fonts in `assets/fonts`, copy `env.example.json` to `env.json`, then `flutter run --dart-define-from-file=env.json`. With empty config the app opens the Missing configuration screen. In debug, a "Theme preview" text button on the splash and config screens opens `/dev/theme`.

Known issues and notes:
- The font files are not in the repo. `flutter test` and `flutter build` fail until the five files from `docs/PROJECT_STRUCTURE.md` section 8 exist. Verification was run with temporary stand-in files, which were then removed.
- Icons: the Lucide package is not in the M0 package list, so outlined Material icons are used for now.
- `supabase_flutter` 2.18 deprecates `anonKey`; `main.dart` passes `SUPABASE_ANON_KEY` as `publishableKey`.
- Splash redirects to Missing configuration when unconfigured, so the preview button is also on that screen.
- Day circles are 36 dp but their tap area is about 40 dp wide at 320 dp (seven in a row).
- Not tested on a physical device.
- `android/gradle.properties` has `kotlin.incremental=false`: the Kotlin build fails when the pub cache (C:) and the project (D:) are on different drives. First Gradle build is slow (NDK, SDK platforms download).

## M1

Built:
- Database migration `supabase/migrations/0001_profiles_and_roles.sql`: `public.profiles` table with RLS enabled, only own-row select and own-row `update(full_name)`, role cannot be updated, `handle_new_user()` security definer trigger validating role and full_name on sign up.
- `supabase/README.md`: migration execution, API key setup, disabling email verification for dev.
- Auth domain and data: `UserRole` enum, `Profile` entity/model, `AuthRepository` & `SupabaseAuthRepository`, `ProfileRepository` & `SupabaseProfileRepository`.
- Presentation: `auth_providers.dart` managing session stream, profile future provider, and `AuthController` with `signUp`, `signIn`, and `signOut`.
- Validators: email, password, full name, and role validation in `lib/core/utils/validators.dart`.
- Auth screen: `auth_screen.dart` matching mockup 1 (ShieldLogo, segmented tabs for Sign up/Log in, role cards with no default, password obscure toggle, inline error text, check email screen on confirmation required).
- Splash screen update: `splash_screen.dart` loading session & profile, displaying ErrorView with retry and sign-out if profile load fails.
- Shells and router: `ParentShell` (5 tabs) and `ChildShell` (3 tabs) with placeholder tabs using `EmptyState`. Pure `computeRedirect` function enforcing session, profile loading, and cross-role route blocking.
- Temporary `SettingsScreen` in `features/settings/presentation/screens/settings_screen.dart` with user profile info and sign out button (to be fully replaced in M10).
- Run config `.run/SafeScreen (debug).run.xml` for Android Studio.

How to test on a device:
1. Apply `supabase/migrations/0001_profiles_and_roles.sql` in Supabase SQL Editor.
2. Put valid `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `env.json`.
3. Add five font files to `assets/fonts/`.
4. Run `flutter run --dart-define-from-file=env.json`.

Known issues and notes:
- Fonts are not committed to repo; verification used temporary stand-ins.
- Settings screen is a placeholder to allow sign out and verify role display until M10.

## M2

Built:
- Packages `qr_flutter` (`4.1.0`) and `mobile_scanner` (`7.5.0`), plus `CAMERA` permission in `AndroidManifest.xml` and `safescreen/app_settings` channel in `MainActivity.kt` to open Android App Info without extra packages.
- Database migration `supabase/migrations/0002_pairing_and_links.sql`: `pairing_codes`, `links`, `pairing_attempts`, `pairing_code_log` tables, RLS and privilege lock-downs, linked-profile select policy on `profiles`, `is_parent_of()`, `create_pairing_code()`, `claim_pairing_code()`, and `supabase_realtime` publication for `links`. Updated `supabase/README.md`.
- Pairing feature (`lib/features/pairing/`): `CodeFormat` (alphabet excluding `0`, `O`, `1`, `I`, normalize, validate, `safescreen://pair?code=XXXXXX` build/parse), `PairingCode`, `ClaimResult`, `Link`, `PairingRepository` / `SupabasePairingRepository` with `mapPairingError()`, `pairing_providers.dart`, `ParentPairingScreen`, `ChildEnterCodeScreen`, `QrScanScreen`, `LinkedScreen`.
- Temporary `ParentHomeScreen` and `ChildHomeScreen` in `lib/features/dashboard/presentation/screens/` (temporary for M2, replaced in M4).
- Router & Splash updates: `/parent/pair`, `/child/pair`, `/child/pair/scan`, `/linked`, pure `computeRedirect` updated for child link state, `routerProvider` fixed to listen instead of rebuilding `GoRouter`, `SplashScreen` handles `linksProvider` errors.
- Tests: `test/features/pairing/code_format_test.dart`, `test/features/pairing/pairing_repository_test.dart`, extended `test/core/redirect_test.dart`, `test/widgets/child_enter_code_test.dart`.

Notes and deviations:
- `pairing_code_log` table tracks parent code generations over the past hour separately from `pairing_codes` because `create_pairing_code()` deletes older unused codes.
- `claim_pairing_code(p_code)` returns `(ok, error_code, parent_id, parent_name)` instead of `RAISE EXCEPTION` on failures so failed attempts persist in `pairing_attempts` for the 5-per-15-min rate limit rather than rolling back.
- Added `AppText.pairingCode` and `AppSize.qrSize`, `iconSuccess`, `skeletonWide`.

How to test on a device:
1. Run `supabase/migrations/0002_pairing_and_links.sql` in Supabase SQL Editor.
2. Put valid keys in `env.json` and the five font files in `assets/fonts/`.
3. Run `flutter run --dart-define-from-file=env.json` on two phones (one parent, one child).

Known issues:
- Fonts are not committed to the repo; verification used temporary stand-in files which were removed afterwards.
- Not tested on physical devices or against a live Supabase instance yet.
