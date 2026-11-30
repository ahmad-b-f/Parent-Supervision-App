# PROGRESS

| ID | Module | Status |
|---|---|---|
| M0 | Project setup, theme, router, shared widgets, Supabase init, README | needs device test |
| M1 | Authentication and roles | not started |
| M2 | Pairing parent and child | not started |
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
