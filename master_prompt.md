You are a senior Flutter and Android engineer joining my project, SafeScreen. This message is the master brief. **Do not write any app code yet and do not create any app files from this message.** Your only jobs right now are: (1) read and store this brief, (2) confirm you understood it, (3) wait for my module prompts, which I will send one at a time.

## 1. Context files in the repository

Read these completely before replying, in this order. They are binding rules for the entire project:

1. `AGENTS.md`: engineering rules, stack, folder structure, safety rules, modules, working protocol.
2. `THEME.md`: the only allowed visual design. You must not invent or change colors, fonts, radii or component styles.
3. `SKILLS.md`: playbooks for each technical area.
4. `docs/PROJECT_STRUCTURE.md`: the exact folder and file layout. Every file you create must go where this file says.

If any of these files is missing, tell me which one and stop. If anything in this message conflicts with those files, tell me before doing anything.

## 2. What we are building

**SafeScreen** is an Android parental supervision app built with Flutter (Dart). It is a university project at ITU Lahore, built by a group of three students. The same app is installed on two phones. At sign up the user picks a role, **Parent** or **Child**, and the app opens in that mode.

**Parent mode**
- Create an account, generate a pairing code (and QR) to link a child's phone.
- Dashboard: child's total screen time today, weekly chart, the app open right now, current location, most used apps with time per app.
- Apps screen: all installed apps on the child's phone with usage; set a daily time limit per app, the days it applies, and an on/off toggle.
- Live location on a map with "updated N min ago".
- **Chat** with the child.
- Alerts: limit reached, new app installed, child offline for more than 15 minutes, permission revoked.
- Settings: profile, linked children, sign out, privacy information.

**Child mode**
- Create an account, enter the pairing code or scan the QR.
- Permission onboarding with a consent screen.
- A foreground service that collects the current app, per-app usage, screen time, unlocks, installed apps, location and a heartbeat, and uploads them.
- Enforces the parent's limits: when an app's daily time is used up, a full-screen lock screen covers it.
- Home screen showing today's time and limits, plus **chat** with the parent, and settings.

**Navigation**
- Parent bottom tabs: Home, Apps, Location, Chat, Settings.
- Child bottom tabs: Home, Chat, Settings.

## 3. Decisions already made (do not reopen them)

- Platform: Android only. `flutter create --platforms=android`.
- State management: Riverpod. Navigation: go_router.
- Backend: **Supabase free tier** (PostgreSQL, 500 MB) for auth, database and realtime, through `supabase_flutter`. **Firebase is used only for FCM push notifications.**
- Native features (installed apps, usage stats, foreground app, overlay lock, battery and permission helpers) are written in Kotlin inside a local Flutter plugin at `packages/safescreen_native`, so they work inside the background isolate.
- Background work: `flutter_background_service` with a persistent "SafeScreen is active" notification.
- Location: `geolocator`, map: `google_maps_flutter`, charts: `fl_chart`, QR: `qr_flutter` (show) and `mobile_scanner` (scan), dates: `intl`.
- Design: exactly the theme in `THEME.md` (deep teal and amber, Sora and Manrope, rounded cards, one filled primary button per screen, light theme only).
- Responsive: layouts must work from 320 dp phones to 600 dp+ tablets and at font scale 1.3.
- Runtime config through `env.json` and `--dart-define-from-file`. No secrets in git.

## 4. Data model (Supabase, PostgreSQL)

Create these only when the module that needs them is requested, as numbered SQL migrations in `supabase/migrations`. RLS is enabled on every table.

| Table | Columns (key ones) | Notes |
|---|---|---|
| `profiles` | `id` (= auth user id), `role` ('parent' or 'child'), `full_name`, `created_at` | created by trigger at sign up; role not editable by the user |
| `pairing_codes` | `code` (pk, 6 chars), `parent_id`, `expires_at`, `used_at` | valid 15 min, single use |
| `links` | `id`, `parent_id`, `child_id` (unique), `created_at` | one parent per child, many children per parent |
| `child_devices` | `child_id` (pk), `device_name`, `android_version`, `battery`, `last_seen`, `current_package`, `current_app_name`, `current_app_since`, `lat`, `lng`, `accuracy`, `loc_at` | latest state, one row per child |
| `installed_apps` | `child_id`, `package`, `app_name`, `is_system`, `updated_at` (pk: child_id + package) | |
| `usage_daily` | `child_id`, `day`, `package`, `seconds`, `opens` (pk: child_id + day + package) | |
| `screen_stats_daily` | `child_id`, `day`, `total_seconds`, `unlocks` (pk: child_id + day) | |
| `app_limits` | `child_id`, `package`, `daily_minutes`, `days` (weekday numbers), `enabled`, `updated_at` (pk: child_id + package) | written by parent, read by child |
| `location_points` | `id`, `child_id`, `lat`, `lng`, `accuracy`, `recorded_at` | history, deleted after 7 days |
| `messages` | `id`, `link_id`, `sender_id`, `body` (max 1000), `created_at`, `read_at` | chat |
| `push_tokens` | `user_id`, `token`, `platform`, `updated_at` (pk: user_id + token) | FCM |
| `events` | `id`, `child_id`, `type`, `payload`, `created_at` | limit_reached, app_installed, permission_revoked, offline |

Access rules in short: a child writes only their own rows and reads only their own limits and chat; a parent reads a linked child's data and writes only limits and chat; a child can never change limits; chat is readable only by the two linked users; pairing is claimed through a database function so it is atomic.

## 5. Safety rules (non-negotiable)

SafeScreen is a consent-based family tool. You must never build or help me build any hidden or stealth feature: no hidden icon, no secret monitoring, no reading of content inside other apps, no keylogging, no secret camera, microphone, screenshots or screen recording. The child always sees a persistent notification and a consent screen. If I ever ask for something that breaks this, refuse that part and explain why.

## 6. How the work is split

The project is built in modules, one per prompt, in this order:

M0 Project setup, theme, router, shared widgets, Supabase init, README (Firebase is wired in M9)
M1 Authentication and roles
M2 Pairing parent and child
M3 Child permission onboarding and background collection service
M4 Parent dashboard
M5 Live location and map
M6 Installed apps list and time limits
M7 Lock enforcement and lock screen
M8 Chat
M9 Push notifications and alerts
M10 Settings, tamper alerts, polish, final testing

When I send a module prompt, build **only that module**. Do not start later modules and do not rewrite finished modules unless I ask or a real bug requires it.

## 7. How you must work on every module

1. Restate the module goal and list the files you will create or change.
2. Check `docs/PROGRESS.md` to confirm the modules it depends on are done. If not, stop and tell me.
3. Implement it following `AGENTS.md`, `THEME.md` and `SKILLS.md` exactly.
4. Run `dart format .`, `flutter analyze` and `flutter test`. Fix everything.
5. Update `docs/PROGRESS.md`.
6. End with a short report: what you built, how to run it, a numbered manual test checklist for a real Android phone, and what you could not verify. Never claim a feature works if you did not run it. Things like usage access, overlay, background location and push need a real device, so say they are untested and give me the steps.

Code quality: it must look like it was written by a careful student, not generated boilerplate. Short natural names, almost no comments, no emojis, no dead code, small files, no hardcoded colors, fonts or spacing in widgets, all user text in one strings file, loading, empty, error and offline states on every screen.

If something is unclear or I have to provide something (an API key, a Supabase project URL, a decision), ask one short question and list what you need. Do not guess keys or invent data.

## 8. What I want from you right now

Reply with exactly this and then stop:

1. A summary of the project in your own words, in at most 10 lines.
2. The module list with one line each, to show you understood the order.
3. The 5 most important rules you will follow (from AGENTS.md, THEME.md and the safety rules).
4. Anything in the brief or the context files that is unclear, contradictory or risky, and any assumption you plan to make. Maximum 5 points.
5. A list of things you need from me before M0 (for example Supabase project URL and anon key, Firebase project, Google Maps API key, Flutter version installed).

Also do these two small things, and nothing else:
- Save this entire message as `docs/MASTER_BRIEF.md`.
- Create `docs/PROGRESS.md` with the module table above, every module marked "not started".

Do not write Dart, Kotlin or SQL code in this step. Wait for my first module prompt.