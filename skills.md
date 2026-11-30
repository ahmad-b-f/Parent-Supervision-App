# SKILLS.md: SafeScreen implementation playbooks

How to implement each technical area of SafeScreen. Use the matching section when working on a module. AGENTS.md rules and THEME.md design always apply on top of these. If a package API differs from what is written here, check the package's current documentation and follow that, then tell the user what changed.

## S1. Flutter structure and state

- Feature-first folders (see AGENTS.md section 5). Each feature: `data/` repositories and models, `domain/` logic, `presentation/` screens and providers.
- Riverpod: use `Provider`, `FutureProvider`, `StreamProvider`, `NotifierProvider`. Keep providers next to the feature that owns them. UI reads providers with `ref.watch`, and triggers actions with `ref.read(...notifier)`.
- Repositories are plain classes that wrap Supabase calls and return typed models. Models are immutable classes with `fromMap` and `toMap` (hand written, no code generation unless the user asks).
- `go_router` with a single router provider. Redirect logic is one function that checks, in order: auth state, role, pairing state (child), permission state (child). Use `ShellRoute` for the bottom navigation shell, one per role.
- Errors: repositories throw a small `AppError` with a user-safe message. Screens show it with the shared error widget or snackbar. Never show raw exceptions.
- Async UI states: always handle `loading`, `data`, `error` and the empty case.

## S2. Supabase auth and database

- Initialize once in `main()` with `Supabase.initialize(url, anonKey)` using values from `--dart-define-from-file`.
- Auth: `signUp` with email and password, then insert the `profiles` row (role, full name) through a database trigger on `auth.users` or an RPC, not from the client after the fact, so a profile always exists. Role is chosen at sign up and cannot be changed by the user afterwards.
- Session persistence is handled by `supabase_flutter`. Do not store tokens manually.
- Queries use typed repository methods. Select only the columns needed. Use `.eq`, `.gte`, `.order`, `.limit`. Paginate lists over 50 rows.
- Writes from the child are upserts with a composite primary key (for example `usage_daily` on `child_id, day, package`) so repeated syncs do not create duplicates.
- RLS: every table has `enable row level security` and explicit policies. Use a `security definer` helper `is_parent_of(child uuid)` that checks `links`. Test policies by trying forbidden reads with a second account.
- Pairing: a database function `claim_pairing_code(code text)` runs as the child. It validates expiry and unused state, creates the `links` row, marks the code used, and returns the parent id. It must be atomic.
- Migrations: numbered SQL files in `supabase/migrations`. Each one is idempotent where possible and starts with a short purpose line.
- Free tier limits: 500 MB database. Keep rows small, store only the latest location in `child_devices` and history rows for 7 days, delete old rows with a scheduled job.

## S3. Realtime chat

- Table `messages(id, link_id, sender_id, body, created_at, read_at)`. Body is limited to 1000 characters by a check constraint. Index on `(link_id, created_at desc)`.
- RLS: a user can read and insert messages only for a `link_id` where they are the parent or the child, and `sender_id` must equal `auth.uid()`. Only the receiver can update `read_at`.
- Load the latest 30 messages, then page older ones when the user scrolls up (cursor on `created_at`).
- Subscribe with Supabase Realtime (`postgres_changes`, filter `link_id=eq.<id>`) for inserts and updates. Dispose the channel when the chat screen closes. Resubscribe when the app returns to the foreground.
- Sending: insert optimistically with a local temporary id, show the bubble at once, replace it when the server row arrives, show a retry action if it fails. Disable the send button for empty or whitespace messages.
- Read status: when the chat screen is visible and messages from the other person are on screen, mark them read with one update. "Seen" shows under the last own message that has `read_at`.
- Unread count for the tab badge: a query or view counting messages where `sender_id <> me` and `read_at is null`.
- Group messages by day for separators. Keep the list reversed (newest at the bottom) with the scroll anchored to the newest message, and handle the keyboard opening.
- Chat stays usable even when apps are locked. The lock screen links to the chat.

## S4. Native Android plugin (Kotlin)

- Create the plugin with `flutter create --template=plugin --platforms=android packages/safescreen_native`, and reference it from the app's `pubspec.yaml` by path. A plugin (not code in `MainActivity`) is required so the methods also work inside the background isolate.
- Use one `MethodChannel` named `safescreen/native`. Methods: `getInstalledApps`, `getUsageToday`, `getUsageForRange`, `getForegroundApp`, `hasUsageAccess`, `openUsageAccessSettings`, `hasOverlayPermission`, `openOverlaySettings`, `isBatteryOptimizationIgnored`, `requestIgnoreBatteryOptimization`, `showLock`, `hideLock`.
- Return plain maps and lists of primitives. Parse them into typed Dart models on the Dart side.
- Run heavy native work (installed apps, usage queries) off the main thread with a coroutine or executor and return the result through the channel result.
- Keep all native strings, package names and permission checks in one place. Handle every exception and return a clear error code instead of crashing.

## S5. Usage stats

- Permission: `PACKAGE_USAGE_STATS` is a special access. Check it with `AppOpsManager.checkOpNoThrow(OPSTR_GET_USAGE_STATS, ...)`. If missing, open `Settings.ACTION_USAGE_ACCESS_SETTINGS` and re-check when the app resumes.
- Per-app time for a day: use `UsageStatsManager.queryEvents(start, end)` and compute foreground time from `ACTIVITY_RESUMED` / `ACTIVITY_PAUSED` (or `MOVE_TO_FOREGROUND` / `MOVE_TO_BACKGROUND` on older API) pairs. Close any open session at the end of the range. This is more accurate than `queryUsageStats` aggregates. Day boundaries use the device's local midnight.
- Current foreground app: read the most recent resume event in the last few seconds. Ignore the launcher and SafeScreen itself when computing "current app" for display, but keep them in total screen time rules as decided in the module.
- Screen time total: sum of foreground time of non-system launcher sessions, or screen-on duration from `SCREEN_INTERACTIVE` / `SCREEN_NON_INTERACTIVE` events. State which one is used.
- Unlock count: `KEYGUARD_HIDDEN` events (or `SCREEN_INTERACTIVE` as fallback).
- Installed apps: `PackageManager.getInstalledApplications`, keep apps that have a launcher intent, return name, package, and whether it is a system app. Icons are optional and sent as small PNG bytes only on demand, never uploaded to Supabase.

## S6. Background service

- Use `flutter_background_service` configured as a foreground service with a persistent notification titled "SafeScreen is active" (this is a safety rule, never hide it).
- The service runs a Dart isolate loop with two cadences: a fast loop every 2 to 3 seconds (foreground app check and limit enforcement, no network), and a sync loop every 30 to 60 seconds (upload usage, status, heartbeat). Location has its own cadence (S7).
- Limits are read from a local cache (`shared_preferences`) and refreshed from Supabase when the app starts, on a Realtime change, and every few minutes as a fallback.
- Upload only changes. If offline, queue the latest payloads locally and flush when the connection returns. Do not queue unlimited data, keep only the latest state plus daily totals.
- Start the service after the child completes onboarding and again after reboot (`RECEIVE_BOOT_COMPLETED`). Stop it on sign out.
- Battery: show the user a battery optimization exemption request and a short explanation. Mention that Xiaomi, Oppo and Vivo phones also need "autostart" enabled, with a settings link when possible.
- Every loop iteration is wrapped in try/catch so one failure never stops the service.

## S7. Location

- Use `geolocator`. Ask permissions in two steps: first while-in-use, then background ("Allow all the time"), each after an explanation screen in the app's own UI.
- Foreground service type location must be declared. Balanced accuracy, distance filter about 25 m, and a time-based update of 15 to 30 seconds while the phone is moving. Slow down when the phone is still.
- Write the latest position to `child_devices` (lat, lng, accuracy, loc_at) on every update, and one history row to `location_points` at most every 2 minutes.
- Parent side: show the latest position on `google_maps_flutter` with one marker, accuracy circle, address text if available, and "Updated N min ago". History view lists the last 24 hours.
- Handle denied, denied forever, location services off and no GPS signal with clear states on both phones.

## S8. Time limits and lock enforcement

- Table `app_limits(child_id, package, daily_minutes, days, enabled)`. `days` is a list of weekday numbers 1 to 7.
- Pure Dart function `isLocked(limit, usedSeconds, now)` returns true when the limit is enabled, today is one of its days, and `usedSeconds >= daily_minutes * 60`. Cover it with unit tests including day boundaries and disabled limits.
- Enforcement loop: every 2 to 3 seconds get the foreground app, look up its limit in the local cache, compute used time for today, and if locked call `showLock(package)`. Exempt: SafeScreen, the dialer, emergency, and the system launcher.
- Native lock: a full-screen overlay view added with `WindowManager` using `TYPE_APPLICATION_OVERLAY`, or a lock activity, drawn to match THEME.md section 7. Tapping OK sends the user to the home screen (`Intent.ACTION_MAIN` with `CATEGORY_HOME`) and removes the overlay. The overlay shows again if the locked app returns to the foreground.
- Be honest in the UI and docs: the app opens for about a second before being covered, and enforcement only works while the service runs. This is not a hard block.
- When a limit is reached, write an `events` row (`limit_reached`) once per package per day so the parent gets one alert.

## S9. Push notifications (FCM)

- Firebase is used only for FCM. Add `google-services.json` (git-ignored), initialize `firebase_core`, request notification permission (Android 13+), and store the token in `push_tokens` on login and on token refresh. Remove it on sign out.
- Sending: a Supabase Edge Function receives a database webhook for new `messages` and new `events`, looks up the receiver's tokens, and calls the FCM HTTP v1 API using a service account stored in Supabase function secrets. The service account is never in the app or the repo.
- Notification content: chat shows the sender name and a short message text, alerts show a short sentence. Tapping opens the right screen through a deep link route.
- Handle foreground messages (show an in-app banner styled with THEME.md), background and terminated states. Do not show a push for a chat the user is currently viewing.
- Create the Android notification channels (chat, alerts, service) with clear names.

## S10. Pairing

- Parent taps "Add child". The app calls a function that creates a 6-character code (uppercase letters and digits, no confusing characters like 0, O, 1, I), valid 15 minutes, single use. The screen shows the code in large text, a QR code of the same code, a countdown, and "Generate new code".
- Child enters the code or scans the QR (`mobile_scanner`, camera permission requested only on this screen). The app calls `claim_pairing_code`. On success, both phones show "Linked" and the parent's child list refreshes through Realtime.
- A child can be linked to exactly one parent in v1. A parent can have several children, and the dashboard has a child switcher when there is more than one.
- Show clear errors: invalid code, expired code, already used, already linked.

## S11. Child onboarding and permissions

Wizard order, one permission per screen, each with a short plain reason and a primary button that opens the right system screen. After each screen, re-check the permission when the app resumes.

1. Consent: what the parent can see (apps used, time per app, current app, location, installed apps) and what the parent cannot see (messages in other apps, photos, passwords, camera, microphone). The child must tap to agree.
2. Usage access.
3. Display over other apps.
4. Location (while in use, then all the time).
5. Notifications.
6. Battery optimization exemption.

The home screen of the child shows a "Setup incomplete" banner in `accent` if any permission is later revoked, and the app writes a `permission_revoked` event.

## S12. Responsive UI

- Build screens with `LayoutBuilder` and flexible widgets. A shared `ContentWidth` wrapper limits content to 600 dp and centers it on wide screens.
- Use `SingleChildScrollView` or `ListView` for every screen that has more than a trivial amount of content. Use `resizeToAvoidBottomInset` and test with the keyboard open.
- Test at 320, 360, 411 and 600 dp widths and at font scale 1.3. Fix every overflow.
- Use `Flexible` and `overflow: TextOverflow.ellipsis` for names and package labels. Never use a fixed width for text.

## S13. Offline and errors

- Parent: show the last known data with "Updated N min ago" when offline, and a quiet offline banner. Do not block the whole screen.
- Child: enforcement works fully offline from the local limits cache. Uploads queue and flush later.
- Chat: messages that fail show a retry action. Never lose a typed message.
- Every network call has a timeout and a clear failure message. Log errors with `debugPrint` only in debug mode.

## S14. Testing

- Unit tests: limit calculation, usage time from events (feed fake event lists), time formatting ("1h 46m"), pairing code format, chat grouping by day.
- Widget tests: shared widgets render with the theme tokens and at large font scale; auth form validation.
- Manual device checklist (always provide it in the module report): which Android version was assumed, steps to grant each permission, steps to see the feature working on two phones, and what to look for.
- Commands before finishing a module: `dart format .`, `flutter analyze`, `flutter test`.

## S15. Documentation and handover

- Keep `docs/PROGRESS.md` as a table of modules with status (not started, in progress, done, needs device test), then a short log per module with files added, how to run, known issues.
- Keep `README.md` short: what the app is, how to set up Supabase and Firebase, how to create `env.json`, how to run on a device.
- Keep `supabase/README.md`: how to apply migrations and deploy edge functions.