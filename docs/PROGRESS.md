# PROGRESS

| ID | Module | Status |
|---|---|---|
| M0 | Project setup, theme, router, shared widgets, Supabase init, README | needs device test |
| M1 | Authentication and roles | needs device test |
| M2 | Pairing parent and child | needs device test |
| M3 | Child permissions onboarding and background collection | needs device test |
| M4 | Parent dashboard | needs device test |
| M5 | Live location and map | needs device test |
| M6 | Installed apps list and time limits | needs device test |
| M7 | Lock enforcement and lock screen | needs device test |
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

## Before submission

- [ ] Run `supabase/dev/restore_pairing_limits.sql` in the Supabase SQL Editor
- [ ] Decide the email confirmation setting in Supabase Auth
- [ ] Remove any test accounts

## M3

Built:
- Local Kotlin plugin `packages/safescreen_native` (`safescreen/native` channel): `AppsReader.kt` (launchable apps excluding SafeScreen + default launcher), `UsageReader.kt` (usage events + foreground app), `PermissionHelper.kt` (usage access check/settings, battery level, device info, notification channel), `SafescreenNativePlugin.kt` (single-thread executor off main thread), and typed Dart API (`NativeApi`, `NativeApp`, `NativeUsageEvent`, `NativeDeviceInfo`).
- Packages `permission_handler` (`12.0.3`) and `flutter_background_service` (`5.1.0`), manifest permissions (only M3 permissions, `<queries>` MAIN/LAUNCHER/HOME without `QUERY_ALL_PACKAGES`), `specialUse` foreground service declaration + subtype property, `ic_stat_safescreen.xml`, `ic_bg_service_small.xml`, and `values/colors.xml`.
- Database migration `supabase/migrations/0003_devices_apps_usage.sql`: `child_devices` (with location columns and `consent_at`), `installed_apps`, `usage_daily`, `screen_stats_daily`, indexes on `(child_id, day)`, check constraints, linked-child-write / linked-parent-read RLS, and `supabase_realtime` for `child_devices`. Updated `supabase/README.md`.
- `onboarding_permissions`: `PermissionState`, `DevicePermissionRepository`, `permissionStateProvider`, shared `PermissionStep` widget, 6 wizard screens (`ConsentScreen`, `UsageAccessScreen`, `OverlayScreen`, `LocationPermissionScreen`, `NotificationPermissionScreen`, `BatteryScreen`), and `SetupWizardScreen` (resume re-check, auto-advance, optional skips, single-step fix mode).
- `monitoring`: `usage_calc.dart`, `sync_policy.dart`, `upload_queue.dart` (latest status + latest per-day snapshot, 7-day / 256 KB cap), `usage_repository.dart`, `device_status_repository.dart`, `installed_apps_repository.dart`, `service_notification.dart` ("SafeScreen is active"), `service_loop.dart` (3s fast loop + 30s sync loop), `background_service.dart` (`onStart` isolate, boot auto-start, stop on sign out).
- Router & temporary `ChildHomeScreen` (replaced in M4): `/child/setup` and `/child/setup/:step` gate, monitoring status card, local today's total + top 5 apps, and `accent` incomplete-setup banner.
- Tests: `usage_calc_test.dart`, `sync_policy_test.dart`, `upload_queue_test.dart`, `permission_state_test.dart`, `permission_wizard_test.dart`, extended `redirect_test.dart`.

Screen time total definition:
- Sum of foreground seconds of all non-excluded launchable apps for the child's local calendar day (`00:00` to `now`), excluding the default home launcher, `com.android.systemui`, and SafeScreen itself.

Notes and token refresh handling:
- Main app and background isolate both access Supabase Auth via `SharedPreferences`. Under Supabase refresh-token rotation, concurrent refreshes can invalidate a token in one isolate. On auth/JWT errors, `ServiceLoop` never signs out or crashes and never logs tokens; it reloads `SharedPreferences`, attempts `recoverSession` from `'supabase.auth.token'`, keeps payloads queued in `UploadQueue`, and retries on the next 30-second tick.
- Added `AppSize.iconCircle` (`72`), `ic_bg_service_small.xml` (required by `flutter_background_service_android`), and `SetupWizardScreen`.
- Added `<intent>` for `MAIN`/`HOME` in `<queries>` so `getDefaultLauncher()` resolves on Android 11+.
- `BootReceiver` via `flutter_background_service` (`autoStartOnBoot: true`) is configured; Android 14/15 and Chinese OEMs (Xiaomi/Oppo/Vivo) may still block `BOOT_COMPLETED` foreground service launches unless battery exemption and OEM Autostart are enabled.
- `permission_handler` was pinned to `^12.0.1` (resolved `12.0.3`) instead of `13.0.2` because `permission_handler_android 14.1.1` requires `compileSdk 37` while AGP 9.1.0 supports up to `36`.

How to test on a device:
1. Run `supabase/migrations/0003_devices_apps_usage.sql` in Supabase SQL Editor.
2. Build/run on a physical child phone (`flutter run --dart-define-from-file=env.json`), link to parent, complete setup wizard, and observe `child_devices`, `usage_daily`, `screen_stats_daily`, and `installed_apps`.

Known issues:
- Not tested on physical Android hardware or against a live Supabase project yet.

## M4

Built:
- Package `fl_chart` (`1.3.2`). No Gradle files, Android files, or database migrations were modified.
- Models and domain logic (`lib/features/dashboard/`): `DeviceStatus`, `UsageItem`, `DailyTotal`, and `week_summary.dart` (`buildWeekSummary`, `topAppsWithShare`, `isDeviceOnline` with 90s threshold, `readablePackageName`, `weekSummarySemantics`).
- Repository and providers: `DashboardRepository` & `SupabaseDashboardRepository` (Realtime stream on `child_devices` filtered by `child_id`, parallel `usage_daily` + `installed_apps` join, 7-day `screen_stats_daily` query) and `dashboard_providers.dart` (`selectedChildIdProvider` persisted in `SharedPreferences`, `clockProvider`, `deviceStatusProvider`, `todayUsageProvider`, `weekTotalsProvider`).
- Dashboard widgets (`lib/features/dashboard/presentation/widgets/`): `ChildSwitcher`, `WeekChart`, `ScreenTimeHero`, `CurrentAppCard`, `TopAppsList`, plus extracted `ChildMonitoringCards` and `DashboardSections` (split to keep screens under 250 lines).
- Replaced temporary M2 `ParentHomeScreen` (header with online/last-seen status and outline add-child button, child switcher, 30s foreground refresh when active & pull-to-refresh, hero + 7-day chart, open right now card, top 3 apps with See all -> `/parent/apps`, loading/empty/waiting/offline/error states) and replaced temporary M3 `ChildHomeScreen` (local today total + top 5 apps preserved, plus online 7-day `ScreenTimeHero` chart hidden silently when offline or errored).
- Added theme tokens in `app_space.dart`, date/time helpers in `date_utils.dart` and `time_format.dart`, and M4 strings in `strings.dart`.
- Tests: `week_summary_test.dart`, `dashboard_repository_test.dart`, and `dashboard_widgets_test.dart` (tested at 320 and 411 dp widths with text scale 1.3).

Screen time and timezone notes:
- Screen time definition matches M3: sum of foreground seconds of all non-excluded launchable apps from local `00:00` to `now` (excluding SafeScreen, `com.android.systemui`, and the default home launcher).
- "Today" and 7-day bar dates on the parent dashboard use the parent phone's local calendar date (assuming parent and child are in the same timezone).
- `deviceStatusProvider`, `todayUsageProvider`, and `weekTotalsProvider` set `retry: (_, _) => null` so Riverpod 3's default exponential retry does not delay initial error views or offline stale-data banners.

How to test on a device:
1. Ensure migrations `0001` through `0003` are applied in Supabase and `env.json` is configured.
2. Run `flutter run --dart-define-from-file=env.json` on two physical phones (parent and child).
3. Link child to parent, complete child setup so background monitoring uploads usage and heartbeats, and verify live updates on Parent Home.

Known issues:
- Not tested on physical Android devices or against a live Supabase project yet.

## M5

Built:
- Packages: `flutter_map` (`8.4.0`), `latlong2` (`0.10.1`), `geolocator` (`14.1.2`), and `geocoding` (`5.0.1`). Replaced `google_maps_flutter` and removed `GOOGLE_MAPS_API_KEY` from `Env`, `env.example.json`, `AGENTS.md`, `README.md`, `supabase/README.md`, and `docs/PROJECT_STRUCTURE.md`.
- Migration `supabase/migrations/0004_location_points.sql`: `location_points` table with lat/lng/accuracy checks, `(child_id, recorded_at desc)` index, and RLS (linked child insert own rows, linked parent select, no client update/delete). Manual cleanup until M10: `delete from public.location_points where recorded_at < now() - interval '7 days';`.
- Domain and data: `LocationPolicy` (200 m accuracy filter, haversine distance, 2 min + 50 m or 10 min history rule, 15 min online stale threshold, 300-point thinning), `LocationPoint`, `LocationRepository` / `SupabaseLocationRepository`, and `DeviceStatus` / `DashboardRepository` extended with `lat`, `lng`, `accuracy`, `loc_at`.
- Child background service: added `FOREGROUND_SERVICE_LOCATION` and `specialUse|location` FGS types in `AndroidManifest.xml`, notification text updated to `"Your parent can see your app usage and location."`, `LocationTracker` (balanced accuracy, 25 m distance filter, 15 s minimum interval), `UploadQueue` bounded location queue (500 points max, preserving saved `loc_at` on null-GPS heartbeats), wired into `ServiceLoop` and `BackgroundServiceController`.
- Parent UI and child status: `MapView` (OpenStreetMap `https://tile.openstreetmap.org/{z}/{x}/{y}.png`, `com.safescreen.safescreen` user-agent, `"OpenStreetMap contributors"` attribution, test seam), `MapCard` (amber pin, `primaryTint` accuracy circle, recenter/zoom), `LocationScreen` (waiting, live, stale, offline, error states, child switcher), `LocationHistoryScreen` (1h/6h/24h chips, `primary` polyline + start/end markers, tap-to-center list), `HomeLocationCard` on Parent Home, `MonitoringStatusCard` location sharing on/off + Turn on button on Child Home, and extra widget files `map_view.dart`, `home_location_card.dart`, `location_widgets.dart`.
- Tests: `location_policy_test.dart`, `location_repository_test.dart`, `location_widgets_test.dart` (320 and 411 dp @ 1.3 scale).

Android 14/15 foreground service & battery notes:
- Android 14/15 requires `FOREGROUND_SERVICE_LOCATION` in the manifest and at least `ACCESS_FINE_LOCATION` / `ACCESS_COARSE_LOCATION` granted at runtime before starting a `location` foreground service (`SecurityException` otherwise), so `BackgroundServiceController` requests `AndroidForegroundType.location` only when location permission is granted and reconfigures/restarts once granted.
- Starting a `location` foreground service from `BOOT_COMPLETED` is restricted on Android 14/15 unless `ACCESS_BACKGROUND_LOCATION` ("Allow all the time") is granted (and OEM Autostart / Android 15 boot rules can still restrict direct boot starts until the child opens the app).
- Battery risk: keeping a balanced `FusedLocationProvider` stream (25 m / 15 s) plus a 30 s network heartbeat increases wakeups and battery drain while moving; mitigated via `LocationAccuracy.medium`, 25 m filter, and throttled history inserts (2–10 min).

How to test on a device:
1. Apply `supabase/migrations/0004_location_points.sql` in Supabase SQL Editor.
2. Run `flutter run --dart-define-from-file=env.json` on parent and child phones and grant "Allow all the time" location on the child.

Known issues:
- Not tested on physical Android hardware, live OpenStreetMap tiles, device geocoder, or live Supabase yet.

## M6

Built:
- Native plugin & manifest: added `getDefaultDialer` / `getSystemPackages` (`self`, `launcher`, `dialer`) to `AppsReader.kt`, `SafescreenNativePlugin.kt`, `NativeApi`, `NativeSystemPackages`, and `<intent><action android:name="android.intent.action.DIAL" /></intent>` in `AndroidManifest.xml`.
- Migration `supabase/migrations/0005_app_limits.sql`: `public.app_limits` (`daily_minutes` 0..1440, non-empty `days` 1..7, SafeScreen excluded), `updated_at` trigger, RLS (linked parent select/insert/update/delete, linked child select only), and `supabase_realtime` publication. Updated `supabase/README.md`.
- Moved forward from M7 to M6: `lib/features/lock/domain/exempt_apps.dart`, `lib/features/lock/data/limits_cache.dart`, and added `lib/features/lock/service/limits_sync.dart` (startup fetch, Realtime listener on `app_limits`, 2-minute fallback refresh in `ServiceLoop` without blocking or crashing offline).
- Domain, data, and UI (`lib/features/apps_limits/`): `LimitRules` (pure weekday/cap/lock/usageLevel checks), `InstalledApp`, `AppLimit`, `AppsRepository` / `SupabaseAppsRepository`, `LimitsRepository` / `SupabaseLimitsRepository`, `apps_providers.dart`, `LimitRowCard` & `LimitEditorHeaderCard`, `TimeStepper` (15m..12h + presets + Block all day), `AppsScreen` (search, All/With limits chips, Show system apps toggle, sort used-first), `LimitEditorScreen` (stepper, DayCircles min-1 check, dark info banner, unsaved-changes guard, remove confirmation), and `ChildLimitsSection` added to `ChildHomeScreen`.
- Added tokens `AppText.stepperValue` (`26` Sora Bold) and `AppSize.stepperBtn` (`48`), route `/parent/apps/limit`, and M6 strings.
- Tests: `limit_rules_test.dart`, `limits_cache_and_repo_test.dart`, and `apps_limits_widgets_test.dart` (tested at 320 and 411 dp @ 1.3 scale).

Notes:
- Exempt apps (SafeScreen, SystemUI, Android Settings, emergency/SafetyHub, Phone/Telecom/InCallUI/dialers, and launchers via `ExemptApps.fixedExemptPackages` + native `getSystemPackages`) are excluded from app limits so the child can always use calls, emergency functions, system settings, and SafeScreen.
- `shared_preferences` keeps separate in-memory caches per Dart isolate; `LimitsCache.reloadAndRead()` calls `await prefs.reload()` before reading cache written by `LimitsSync` in the background service isolate.
- Nothing is enforced/blocked yet on the child phone; lock overlay and enforcement are M7.

How to test on a device:
1. Run `supabase/migrations/0005_app_limits.sql` in Supabase SQL Editor.
2. Open the Apps tab on the parent phone, set a limit or Block all day, and observe `Your limits` on the child phone home screen.

Known issues:
- Not tested on physical Android phones or against a live Supabase project yet.

## M7

Built:
- Migration `supabase/migrations/0006_events.sql`: idempotent `public.events` (`limit_reached`, `app_installed`, `permission_revoked`, `offline`, `<2000`-byte `payload` check, `unique(child_id, dedupe_key)`, index on `(child_id, created_at desc)`), linked-child insert / linked-parent select RLS, and `supabase_realtime` publication. Updated `supabase/README.md`.
- Required overlay permission: updated `PermissionState.requiredComplete` (`consentGiven && usageAccess && isNotificationGranted && isOverlayGranted`), removed the skip option in `OverlayScreen` / `SetupWizardScreen`, and updated permission & router tests.
- Native lock overlay (`packages/safescreen_native`): `LockOverlay.kt`, `lock_overlay.xml`, `colors.xml`, `ic_lock.xml`, `bg_lock_icon_box.xml`, `bg_lock_ok_button.xml`, and 5 static `.ttf` fonts in `res/font/`. Exposes `showLock`, `hideLock`, `isLockShowing`, `hasOverlayPermission`, and `showAlertNotification` via `SafescreenNativePlugin.kt` & `NativeApi`. All displayed text is passed from Dart (`strings.dart`). Includes a 10-second safety watchdog, OK button -> Android home screen, and "Ask for more time" -> `safescreen://child/chat`.
- Deep link routing: `<intent-filter>` in `AndroidManifest.xml`, `onCreate`/`onNewIntent` -> `safescreen/deep_links` channel in `MainActivity.kt`, and `SafeScreenApp` navigating to `/child/chat` (only for linked, setup-complete children).
- Lock logic & enforcement (`lib/features/lock/` & `lib/features/monitoring/`): `LockDecision.decide`, adaptive 1s/3s `SyncPolicy.fastLoopIntervalFor`, `UsageTracker`, `LockEventRepository`, bounded 50-event queue in `UploadQueue`, `LimitsSync.onLimitsChanged`, `EnforcementLoop` wired into `ServiceLoop`, `hideLock()` on service stop, and `"Time's up"` in `AppColors.danger` inside `ChildLimitsSection`.
- Tests: `lock_decision_test.dart`, `usage_tracker_test.dart`, `enforcement_loop_test.dart`, plus updated `sync_policy_test.dart`, `upload_queue_test.dart`, `permission_state_test.dart`, `redirect_test.dart`, `permission_wizard_test.dart`, and `apps_limits_widgets_test.dart` (tested at 320 and 411 dp @ 1.3 scale).

Notes:
- Overlay permission is now required before leaving `/child/setup`; revoking it triggers the setup gate and notifies once per day if locked while missing.
- Safety watchdog removes the overlay automatically after 10s if `showLock` stops arriving (e.g. force-stop or service crash), and `hideLock` runs on stop/sign-out.
- Adaptive fast loop polls every 1s when any active limit is reached or the foreground app has under 10 minutes left, otherwise 3s.
- Honest limits: a newly limited or expired app can remain visible for up to 3s (or 1s in adaptive mode) before the overlay appears, and locking only works while the background service is running.

How to test on a device:
1. Run `supabase/migrations/0006_events.sql` in the Supabase SQL Editor.
2. Grant overlay permission on the child phone, set "Block all day" or a 1-minute limit from the parent phone (or via SQL), open the limited app, verify the overlay, OK, "Ask for more time", live unblocking, offline queue, and 10s watchdog on force-stop.

Known issues:
- Not tested on physical Android phones or against a live Supabase project yet.
- Midnight rollover logic is verified by unit tests only (`usage_tracker_test.dart`).
