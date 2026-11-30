<<<<<<< HEAD
# SafeScreen

SafeScreen is an Android parental supervision app built with Flutter. One app is installed on two phones, and the role chosen at sign up (parent or child) decides which mode it opens in. It is a consent-based family tool: the child is always told what is shared and always sees that monitoring is active.

## Features

**Parent mode**
- See the child's screen time, the apps used and the time spent in each one.
- See which app is open right now and the child's live location on a map.
- Set daily time limits per app, with days of the week and an on/off switch.
- Receive alerts: limit reached, new app installed, child offline, permission revoked.

**Child mode**
- Collects usage and location in the background and shows a persistent notification while doing so.
- Enforces limits with a lock screen when the daily time for an app is used up.
- Shows today's time and the limits that apply.

**Chat**
- One-to-one text chat between a parent and their linked child, with realtime delivery, timestamps, "Seen" status, an unread badge and push notifications.

## Tech stack

- Flutter (Dart), Android only
- Riverpod for state management
- go_router for navigation
- Supabase (Auth, Realtime, PostgreSQL) via `supabase_flutter`
- Firebase Cloud Messaging for push notifications
- Kotlin native plugin for usage statistics, permissions and the lock overlay

## Prerequisites

- Flutter SDK (stable channel)
- Android SDK with platform tools
- A physical Android phone (usage access, overlay and background location cannot be tested on an emulator in a meaningful way)
- A Supabase account (free tier is enough)
- Later modules: a Firebase project for push notifications and a Google Maps API key

## Getting started

1. Clone the repository.
2. Download the Sora and Manrope fonts from Google Fonts and place these five files in `assets/fonts`: `Sora-SemiBold.ttf`, `Sora-Bold.ttf`, `Manrope-Regular.ttf`, `Manrope-SemiBold.ttf`, `Manrope-Bold.ttf`.
3. Copy `env.example.json` to `env.json` and fill in `SUPABASE_URL`, `SUPABASE_ANON_KEY` and `GOOGLE_MAPS_API_KEY`. This file is git-ignored.
4. Run `flutter pub get`.
5. Run `flutter run --dart-define-from-file=env.json`.

If `env.json` is missing or empty, the app opens a "Missing configuration" screen instead of starting.

## Project structure

The code is organised feature first under `lib/features`, with shared theme, widgets, router and services under `lib/core`. The exact place of every file is listed in [docs/PROJECT_STRUCTURE.md](docs/PROJECT_STRUCTURE.md).

## Modules and progress

| ID | Module | Status |
|---|---|---|
| M0 | Project setup, theme, router, shared widgets, Supabase init | Done, needs device test |
| M1 | Authentication and roles | Done, needs device test |
| M2 | Pairing parent and child | Not started |
| M3 | Child permissions onboarding and background collection | Not started |
| M4 | Parent dashboard | Not started |
| M5 | Live location and map | Not started |
| M6 | Installed apps list and time limits | Not started |
| M7 | Lock enforcement and lock screen | Not started |
| M8 | Chat | Not started |
| M9 | Push notifications and alerts | Not started |
| M10 | Settings, tamper alerts, polish, final testing | Not started |

Details and the log of each module are in [docs/PROGRESS.md](docs/PROGRESS.md).

## Working with the AI agent

This project is built module by module with an AI coding agent. The rules it follows are in [AGENTS.md](AGENTS.md), the only allowed visual design is in [THEME.md](THEME.md), and the implementation playbooks are in [SKILLS.md](SKILLS.md).

## Privacy and safety

- The child's phone always shows a persistent notification while monitoring is active.
- The child sees a consent screen on first run that lists exactly what the parent can see.
- There is no hidden mode, no hidden icon and no way to hide the app from the app list.
- The app never reads the content of other apps: no keylogging, no screen reading, no notification content, no camera, microphone or screen recording.
- A parent can only access the data of children linked to them.

## Team

Information Technology University, Lahore

- Ahmad Bin Farooq, BSCS25011
- Zaid Hassan, BSCS25095
- Aryan Asif, BSCS25032
=======
# Parent-Supervision-App
>>>>>>> 996842648feccb760cac5c5f832a4373f9b5d0e6
