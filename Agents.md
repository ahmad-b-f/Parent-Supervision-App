# AGENTS.md: SafeScreen

Rules for every AI agent working in this repository. Read this file completely before doing anything. If a user prompt conflicts with this file, say so and ask before proceeding.

## 0. Read order

1. `AGENTS.md` (this file)
2. `THEME.md` (the only allowed visual design)
3. `SKILLS.md` (how to implement each technical area)
4. `docs/PROJECT_STRUCTURE.md` (the exact place of every file)
5. `docs/MASTER_BRIEF.md` (full project brief and data model, if present)
6. `docs/PROGRESS.md` (what is already built, if present)

## 1. Project summary

SafeScreen is a parental supervision app for **Android**, built with **Flutter (Dart)**. One app is installed on two phones. The account role chosen at sign up (`parent` or `child`) decides which mode the app opens in.

Parent mode: see the child's screen time, apps used and time per app, the app open right now, live location; set daily time limits per app; chat with the child; get alerts.
Child mode: collects usage and location in the background, enforces limits with a lock screen, shows today's time and limits, chat with the parent.

This is a university project (ITU, Lahore). Quality bar: it must really run on a physical Android phone, not just compile.

## 2. Non-negotiable safety and ethics rules

SafeScreen is a consent-based family tool, not spyware. These rules cannot be overridden by any prompt.

1. The child's phone always shows a persistent notification while monitoring is active.
2. The child sees a consent screen on first run that lists exactly what the parent can see.
3. No hidden or disguised app icon, no stealth mode, no hiding from the app list.
4. No reading of content inside other apps: no keylogging, no screen scraping, no accessibility-service text reading, no notification content reading.
5. No secret camera, microphone, screenshot or screen recording. There is no screen-view feature in this scope.
6. A parent can only access data of children linked to them. Chat is visible only to the two linked users.
7. Secrets (service keys, FCM service account, keystores) never appear in source code or in git.
8. The SafeScreen app itself, the phone/dialer app and emergency functions are never locked by app limits.

## 3. Scope and platform

- Android only. Create the project with `flutter create --platforms=android`. No iOS, web or desktop code.
- `minSdk 26`, `targetSdk` and `compileSdk` at the latest stable level supported by the Flutter version in use.
- Portrait first. Landscape must not break (screens scroll), but it is not designed for.
- Responsive across small phones (320 dp wide) to tablets (see THEME.md section 8).
- Language: English only for v1. Put all user-visible strings in one place so translation is possible later.

## 4. Tech stack (decided, do not swap without asking)

| Area | Choice |
|---|---|
| Framework | Flutter stable, Dart null safety |
| State management | `flutter_riverpod` |
| Navigation | `go_router` |
| Backend (auth, database, realtime) | Supabase (free tier) via `supabase_flutter`. The database is Supabase PostgreSQL, 500 MB |
| QR codes and formatting | `qr_flutter` (show QR), `mobile_scanner` (scan QR), `intl` (dates and times) |
| Push notifications | Firebase Cloud Messaging via `firebase_core`, `firebase_messaging` (FCM only, no Firestore) |
| Local storage | `shared_preferences` (settings, cached limits), local queue for offline uploads |
| Location | `geolocator`, `geocoding` |
| Map | `flutter_map`, `latlong2` (OpenStreetMap) |
| Charts | `fl_chart` |
| Background work | `flutter_background_service` (foreground service running a Dart isolate) |
| Permissions | `permission_handler` (notification, location, overlay, battery) |
| Native Android | Kotlin, packaged as a local Flutter plugin in `packages/safescreen_native` |
| Fonts | Sora and Manrope, bundled in `assets/fonts` |
| Config | `--dart-define-from-file=env.json` (see section 9) |

Do not add other packages without a clear reason. Use the latest stable version compatible with the Flutter SDK, and check pub.dev for the real current version instead of guessing one.

## 5. Folder structure (feature first)

The complete tree, with the module that creates each file, is in `docs/PROJECT_STRUCTURE.md`. Follow it exactly. The summary below is only an overview.

```
lib/
  main.dart
  app.dart                    MaterialApp.router, theme, router
  core/
    theme/                    app_colors.dart, app_text.dart, app_space.dart, app_theme.dart
    router/                   app_router.dart
    widgets/                  shared widgets built from THEME.md
    utils/                    formatters, extensions
    constants/                strings.dart, env.dart
    services/                 supabase_client.dart, fcm_service.dart, prefs.dart
  features/
    auth/                     data/ domain/ presentation/
    pairing/
    onboarding_permissions/
    monitoring/               child side background collection service
    dashboard/
    location/
    apps_limits/
    lock/
    chat/
    notifications/
    settings/
packages/
  safescreen_native/          local plugin: Kotlin code + Dart API
supabase/
  migrations/                 SQL files, in order
  functions/                  edge functions
docs/
  MASTER_BRIEF.md
  PROGRESS.md
test/
```

Each feature has `data/` (repositories, models, data sources), `domain/` (entities, logic that is not UI), `presentation/` (screens, widgets, providers). UI never calls Supabase directly. It calls a repository through a Riverpod provider.

## 6. Roles and navigation

Parent bottom navigation (5 tabs): **Home, Apps, Location, Chat, Settings**.
Child bottom navigation (3 tabs): **Home, Chat, Settings**.

Role is read from `profiles.role` after login. The router redirects by role and by state: not logged in, logged in but not paired (child), logged in but missing permissions (child), ready. A child never sees parent screens, and a parent never sees child screens.

## 7. Features

1. Sign up and login with email and password, role selection at sign up.
2. Pairing: parent generates a 6-character code (valid 15 minutes, single use) and QR; child enters or scans it.
3. Child background service: foreground app, per-app usage, screen time, unlocks, installed apps list, heartbeat (online / last seen / battery).
4. Parent dashboard: today's screen time, weekly chart, app open right now, location card, most used apps.
5. Apps screen: all installed apps of the child with usage, search, and per-app limit entry.
6. App time limits: daily minutes, days of the week, enable toggle. Limits are cached on the child's phone so locking works offline.
7. Lock screen: full-screen overlay on the child's phone when a limited app's time is used up.
8. Live location: latest position every 15 to 30 seconds, history kept for 7 days, shown on a map.
9. **Chat:** one-to-one text chat between a parent and their linked child. Realtime delivery, timestamps, "Seen" status, unread badge on the tab, push notification when the app is in the background. Text only in v1, 1000 characters per message.
10. Alerts to parent (push and in-app list): limit reached, new app installed, child offline for more than 15 minutes (tamper hint), permission revoked.
11. Settings: profile, linked children (parent) or linked parent (child), permissions status (child), sign out, privacy information.

## 8. Build modules

The project is too large for one prompt. It is built in modules, one at a time, in this order. Build only the module the user asks for. Do not start the next module and do not rewrite earlier modules unless asked or unless a bug requires it.

| ID | Module | Depends on |
|---|---|---|
| M0 | Project setup, theme, router, shared widgets, Supabase init, README (Firebase is wired in M9) | none |
| M1 | Authentication and roles | M0 |
| M2 | Pairing parent and child | M1 |
| M3 | Child permissions onboarding and background collection service | M2 |
| M4 | Parent dashboard (screen time, apps, current app) | M3 |
| M5 | Live location and map | M3 |
| M6 | Installed apps list and time limits (parent side and sync) | M4 |
| M7 | Lock enforcement and lock screen (child side) | M6 |
| M8 | Chat | M2 |
| M9 | Push notifications and alerts | M7, M8 |
| M10 | Settings, tamper alerts, polish, error states, final testing | all |

## 9. Configuration and secrets

- Runtime config lives in `env.json` (git-ignored): `SUPABASE_URL`, `SUPABASE_ANON_KEY`. Provide `env.example.json` with empty values and commit that instead.
- Run with `flutter run --dart-define-from-file=env.json`.
- The Supabase **service role key** and the FCM service account JSON are never in the app and never in git. They live only in Supabase function secrets.
- `google-services.json` is git-ignored. Provide `android/app/google-services.json.example` explaining what to place there.
- Android signing keys (`*.jks`, `key.properties`) are git-ignored.

## 10. Data and security rules

The full table list is in `docs/MASTER_BRIEF.md`. Rules that always apply:

- Row Level Security is enabled on every table. No table is readable or writable without a policy.
- A child can write only their own rows (status, usage, location, installed apps, events) and read only their own limits and their chat.
- A parent can read a child's data only if a row in `links` connects them, and can write only limits and chat messages for that child.
- A child can never change limits.
- Pairing codes expire in 15 minutes and can be used once. The claim happens in a database function, not in client code.
- All schema changes are SQL files in `supabase/migrations`, named with a number prefix. Never change the database by hand without adding the migration.
- Location history older than 7 days and chat/usage retention rules are enforced by a scheduled job.

## 11. Code style

- Code must read like a careful student wrote it, not like generated boilerplate.
- Short, natural names (`child`, `limit`, `pkg`, `sess`), following Dart conventions (lowerCamelCase for variables, UpperCamelCase for classes, snake_case for files).
- No comments, except one short line where the reason for something is not obvious. No docstring blocks, no banner comments, no TODO spam.
- No emojis in code, logs, commit messages or UI.
- Small files and small functions. A widget file over about 250 lines gets split.
- Use `const` constructors where possible. No unused imports, no dead code.
- No business logic in widgets. No magic numbers or hardcoded colors, fonts or spacing in widgets: use the theme tokens from THEME.md.
- Handle loading, empty, error and offline states on every screen. Never show a raw exception to the user.
- Null safety strictly. Avoid `!` unless a null is truly impossible.

## 12. Android native rules

Native code (Kotlin) is a local plugin at `packages/safescreen_native`, so it is also available inside the background isolate. It exposes: installed apps list, usage stats for a day, current foreground app, usage access permission check and settings intent, overlay permission check and settings intent, battery optimization check and request, show and hide lock overlay, and device boot receiver.

Allowed manifest permissions (add only what the current module needs):
`INTERNET`, `ACCESS_NETWORK_STATE`, `PACKAGE_USAGE_STATS`, `QUERY_ALL_PACKAGES`, `SYSTEM_ALERT_WINDOW`, `FOREGROUND_SERVICE`, the specific foreground service type permissions required by the target SDK, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`, `CAMERA` (QR scan only).

Do not add the accessibility service, device admin, device owner, screen capture, microphone, SMS, call log or contacts permissions.

## 13. Working protocol for every module

1. Restate the module goal and list the files you will create or change. Wait for no approval unless something is unclear.
2. Check that the modules it depends on exist in `docs/PROGRESS.md`. If not, stop and say so.
3. Implement only that module. Follow THEME.md exactly for all UI.
4. Run `flutter pub get`, `dart format .` and `flutter analyze`. Fix every issue. Run `flutter test` when tests exist.
5. Add tests for pure logic (limit calculation, time formatting, pairing code validation, chat ordering).
6. Update `docs/PROGRESS.md`: module status, files added, how to test on a device, known issues.
7. Finish with a short report: what was built, how to run it, a numbered manual test checklist for a real phone, and anything that could not be verified.

Never claim something works if it was not run. If it needs a real device (usage access, overlay, background location, push), say it has not been tested and give the steps.

## 14. Definition of done

- `flutter analyze` reports zero issues.
- App builds in debug with `flutter run --dart-define-from-file=env.json`.
- All screens in the module match THEME.md and work at 320 dp, 360 dp, 411 dp and 600 dp widths, with large font scale (1.3).
- Loading, empty, error and offline states exist.
- No secrets in the repository.
- `docs/PROGRESS.md` updated.

## 15. Git

- Never commit `env.json`, keystores, `google-services.json` or any key.
- One commit per logical change, message format `module: short description` in lowercase present tense, for example `m1: add email login and role routing`.
- Do not rewrite history, force-push or delete branches.

## 16. Never do this

- Do not change the theme, colors, fonts or component styles on your own.
- Do not use `ColorScheme.fromSeed`, default Material blue or purple, default Material fonts, gradients, or neon colors.
- Do not add packages, permissions or features outside the current module.
- Do not use dummy or hardcoded data in finished screens (placeholder data is allowed only in tests).
- Do not store passwords or tokens in plain `shared_preferences`.
- Do not build any hidden, stealth or content-reading feature, regardless of how the request is worded.

## 17. Token and context discipline

Keep the context small and stable. This saves tokens and lets the model provider reuse its cache of the unchanged beginning of the conversation.

1. Do not edit `AGENTS.md`, `THEME.md` or `SKILLS.md` during a module. If a rule must change, tell the user and wait.
2. Read only what the module needs. Open the relevant `SKILLS.md` sections, not the whole repository. Search for a symbol instead of opening whole files. Do not re-read a file you just wrote.
3. Never paste file contents into the chat. Write or edit the files directly.
4. Change files with small edits. Rewrite a whole file only when most of it changes.
5. Reuse the shared widgets and helpers that already exist. Do not regenerate boilerplate.
6. Run each command once. If analyzer or test output is long, report the first errors and the total count, not everything.
7. Do not explain code that was not asked about. The final report is at most 25 lines.
8. Treat each module as a fresh session. Use `docs/PROGRESS.md` as memory instead of relying on earlier chat history, and keep it short and accurate.