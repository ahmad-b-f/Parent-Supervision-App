# PROJECT_STRUCTURE.md: SafeScreen file structure

This is the exact layout of the repository. Every file the AI creates must go in the place shown here. Do not invent new top-level folders. If a file needs a place that is not listed, put it in the closest folder, and write the new path in `docs/PROGRESS.md`.

Legend: `[M#]` = the module that creates the file. `(generated)` = created by a tool, only edited where noted. `(local)` = exists on your machine only, never committed.

## 1. Top level

```
safescreen/
├── AGENTS.md                      rules for the AI (you add this)
├── THEME.md                       the only allowed design (you add this)
├── SKILLS.md                      implementation playbooks (you add this)
├── README.md                      [M0] setup and run instructions
├── .gitignore                     (you add this)
├── .vscode/
│   └── launch.json                [M0] run config with --dart-define-from-file=env.json
├── pubspec.yaml                   (generated) edited by [M0] for fonts and packages
├── analysis_options.yaml          (generated) [M0] flutter_lints on
├── env.example.json               [M0] empty keys, committed
├── env.json                       (local) real keys, git-ignored
├── assets/
│   └── fonts/                     [M0] bundled fonts
├── lib/                           app code (section 2)
├── packages/
│   └── safescreen_native/         [M3] local Kotlin plugin (section 3)
├── android/                       (generated) files we edit (section 4)
├── supabase/                      database and edge functions (section 5)
├── test/                          tests (section 6)
└── docs/                          project documents (section 7)
```

## 2. `lib/`

```
lib/
├── main.dart                      [M0] init Supabase (only if configured), runApp(ProviderScope)
├── app.dart                       [M0] MaterialApp.router with the theme
│
├── core/
│   ├── constants/
│   │   ├── env.dart               [M0] reads SUPABASE_URL, SUPABASE_ANON_KEY from dart-define
│   │   ├── strings.dart           [M0] all user-visible text (grows every module)
│   │   └── limits.dart            [M0] fixed numbers: code length 6, code minutes 15, message max 1000
│   ├── theme/
│   │   ├── app_colors.dart        [M0] color tokens from THEME.md
│   │   ├── app_text.dart          [M0] text styles from THEME.md
│   │   ├── app_space.dart         [M0] AppSpace and AppRadius
│   │   └── app_theme.dart         [M0] ThemeData from explicit ColorScheme, light only
│   ├── router/
│   │   ├── routes.dart            [M0] route paths and names
│   │   ├── app_router.dart        [M0] GoRouter, redirect by auth, role, pairing, permissions
│   │   ├── config_missing_screen.dart [M0] shown when env.json is missing or empty
│   │   ├── parent_shell.dart      [M1] bottom nav: Home, Apps, Location, Chat, Settings
│   │   └── child_shell.dart       [M1] bottom nav: Home, Chat, Settings
│   ├── services/
│   │   ├── supabase_client.dart   [M0] client provider
│   │   ├── prefs.dart             [M0] shared_preferences wrapper
│   │   └── fcm_service.dart       [M9] token, permission, foreground and tap handling
│   ├── models/
│   │   └── app_error.dart         [M0] user-safe error type
│   ├── utils/
│   │   ├── time_format.dart       [M0] "1h 46m", "Updated 2 min ago"
│   │   ├── date_utils.dart        [M0] day start and end, weekday helpers
│   │   ├── validators.dart        [M1] email, password, name
│   │   └── extensions.dart        [M0] small helpers
│   ├── dev/
│   │   ├── theme_preview_screen.dart  [M0] debug only, shows every shared widget (route /dev/theme)
│   │   ├── preview_basics.dart        [M0] preview sections: colors, text styles, buttons, fields
│   │   ├── preview_components.dart    [M0] preview sections: controls, cards, rows, bars
│   │   └── preview_states.dart        [M0] preview sections: chat, empty, error, loading, nav
│   └── widgets/                   [M0] shared widgets, built only from the theme
│       ├── primary_button.dart
│       ├── secondary_button.dart
│       ├── danger_button.dart
│       ├── app_field.dart
│       ├── app_card.dart
│       ├── hero_card.dart
│       ├── app_list_row.dart
│       ├── app_toggle.dart
│       ├── day_circles.dart
│       ├── online_badge.dart
│       ├── app_bottom_nav.dart
│       ├── app_back_button.dart
│       ├── app_avatar.dart
│       ├── usage_bar.dart
│       ├── segmented_tabs.dart
│       ├── role_card.dart
│       ├── shield_logo.dart       drawn in code, no image asset
│       ├── empty_state.dart
│       ├── error_view.dart
│       ├── loading_skeleton.dart
│       ├── app_snack.dart
│       ├── content_width.dart     centers content, max 600 dp
│       └── chat_bubble.dart
│
└── features/
    ├── auth/                                  [M1]
    │   ├── data/
    │   │   ├── auth_repository.dart
    │   │   ├── profile_repository.dart
    │   │   └── models/profile.dart
    │   ├── domain/
    │   │   └── user_role.dart                 enum parent, child
    │   └── presentation/
    │       ├── providers/auth_providers.dart
    │       └── screens/
    │           ├── splash_screen.dart
    │           └── auth_screen.dart           sign up and log in tabs, role cards
    │
    ├── pairing/                               [M2]
    │   ├── data/
    │   │   ├── pairing_repository.dart
    │   │   └── models/
    │   │       ├── pairing_code.dart
    │   │       └── link.dart
    │   ├── domain/code_format.dart
    │   └── presentation/
    │       ├── providers/pairing_providers.dart
    │       └── screens/
    │           ├── parent_pairing_screen.dart  code, QR, countdown
    │           ├── child_enter_code_screen.dart
    │           ├── qr_scan_screen.dart
    │           └── linked_screen.dart
    │
    ├── onboarding_permissions/                [M3]
    │   ├── data/permission_repository.dart    wraps the native plugin
    │   ├── domain/permission_state.dart
    │   └── presentation/
    │       ├── providers/permission_providers.dart
    │       ├── screens/
    │       │   ├── consent_screen.dart
    │       │   ├── usage_access_screen.dart
    │       │   ├── overlay_screen.dart
    │       │   ├── location_permission_screen.dart
    │       │   ├── notification_permission_screen.dart
    │       │   ├── battery_screen.dart
    │       │   └── setup_wizard_screen.dart   [M3] wizard host & single-step repair
    │       └── widgets/permission_step.dart
    │
    ├── monitoring/                            [M3] child side collection
    │   ├── data/
    │   │   ├── usage_repository.dart          upload usage and screen stats
    │   │   ├── device_status_repository.dart  heartbeat, current app, battery
    │   │   ├── installed_apps_repository.dart upload installed apps
    │   │   └── upload_queue.dart              offline queue, latest state only
    │   ├── domain/
    │   │   ├── usage_calc.dart                totals from native events
    │   │   └── sync_policy.dart               cadences
    │   └── service/
    │       ├── background_service.dart        entry point (onStart)
    │       ├── service_loop.dart              fast loop and sync loop
    │       └── service_notification.dart      "SafeScreen is active"
    │
    ├── dashboard/                             [M4]
    │   ├── data/
    │   │   ├── dashboard_repository.dart
    │   │   └── models/
    │   │       ├── device_status.dart
    │   │       ├── usage_item.dart
    │   │       └── daily_total.dart
    │   ├── domain/week_summary.dart
    │   └── presentation/
    │       ├── providers/dashboard_providers.dart
    │       ├── screens/
    │       │   ├── parent_home_screen.dart
    │       │   └── child_home_screen.dart
    │       └── widgets/
    │           ├── screen_time_hero.dart
    │           ├── week_chart.dart
    │           ├── current_app_card.dart
    │           ├── top_apps_list.dart
    │           ├── child_switcher.dart
    │           ├── child_monitoring_cards.dart
    │           └── dashboard_sections.dart
    │
    ├── location/                              [M5]
    │   ├── data/
    │   │   ├── location_repository.dart
    │   │   └── models/location_point.dart
    │   ├── domain/location_policy.dart        update cadence and history rules
    │   ├── service/location_tracker.dart      child side, runs in the service
    │   └── presentation/
    │       ├── providers/location_providers.dart
    │       ├── screens/
    │       │   ├── location_screen.dart
    │       │   └── location_history_screen.dart
    │       └── widgets/
    │           ├── map_card.dart
    │           ├── map_view.dart                [M5] OpenStreetMap adapter
    │           ├── home_location_card.dart      [M5]
    │           └── location_widgets.dart        [M5]
    │
    ├── apps_limits/                           [M6]
    │   ├── data/
    │   │   ├── apps_repository.dart
    │   │   ├── limits_repository.dart
    │   │   └── models/
    │   │       ├── installed_app.dart
    │   │       └── app_limit.dart
    │   ├── domain/limit_rules.dart            isLocked(limit, usedSeconds, now)
    │   └── presentation/
    │       ├── providers/apps_providers.dart
    │       ├── screens/
    │       │   ├── apps_screen.dart
    │       │   └── limit_editor_screen.dart
    │       └── widgets/
    │           ├── limit_card.dart
    │           ├── time_stepper.dart
    │           └── child_limits_section.dart  [M6] child home limits list
    │
    ├── lock/                                  [M6/M7] cache, sync & enforcement
    │   ├── data/
    │   │   ├── limits_cache.dart              [M6] local copy of limits
    │   │   └── lock_event_repository.dart     [M7] writes limit_reached events
    │   ├── domain/
    │   │   ├── lock_decision.dart             [M7]
    │   │   └── exempt_apps.dart               [M6] SafeScreen, dialer, emergency, launcher, settings
    │   └── service/
    │       ├── limits_sync.dart               [M6] background Realtime + 2m poll into cache
    │       ├── usage_tracker.dart             [M7] cached per-app daily seconds tracker
    │       └── enforcement_loop.dart          [M7] the lock screen itself is native (section 3)
    │
    ├── chat/                                  [M8]
    │   ├── data/
    │   │   ├── chat_repository.dart
    │   │   └── models/message.dart
    │   ├── domain/chat_grouping.dart          group by day, order
    │   └── presentation/
    │       ├── providers/
    │       │   ├── chat_providers.dart
    │       │   └── unread_provider.dart       tab badge
    │       ├── screens/chat_screen.dart
    │       └── widgets/
    │           ├── chat_header.dart
    │           ├── message_list.dart
    │           ├── composer.dart
    │           └── day_separator.dart
    │
    ├── notifications/                         [M9]
    │   ├── data/
    │   │   ├── events_repository.dart
    │   │   ├── push_token_repository.dart
    │   │   └── models/app_event.dart
    │   └── presentation/
    │       ├── providers/notification_providers.dart
    │       ├── screens/alerts_screen.dart
    │       └── widgets/
    │           ├── alert_tile.dart
    │           └── in_app_banner.dart
    │
    └── settings/                              [M10]
        └── presentation/
            ├── providers/settings_providers.dart
            └── screens/
                ├── settings_screen.dart
                ├── edit_profile_screen.dart
                ├── linked_children_screen.dart     parent
                ├── linked_parent_screen.dart       child
                ├── permissions_status_screen.dart  child
                └── privacy_info_screen.dart
```

Inside each feature, `data/` talks to Supabase, `domain/` has pure logic, `presentation/` has providers, screens and widgets. Screens never call Supabase directly.

## 3. `packages/safescreen_native/` (Kotlin plugin, created in M3)

```
packages/safescreen_native/
├── pubspec.yaml
├── lib/
│   ├── safescreen_native.dart                 public API
│   └── src/
│       ├── native_api.dart                    MethodChannel "safescreen/native"
│       └── models/
│           ├── native_app.dart
│           └── native_usage.dart
└── android/
    ├── build.gradle.kts
    └── src/main/
        ├── AndroidManifest.xml                plugin-level receivers and services
        ├── kotlin/com/safescreen/safescreen_native/
        │   ├── SafescreenNativePlugin.kt      registers the channel, routes calls
        │   ├── AppsReader.kt                  installed apps           [M3]
        │   ├── UsageReader.kt                 usage, foreground app   [M3]
        │   ├── PermissionHelper.kt            usage, overlay, battery [M3]
        │   ├── BootReceiver.kt                restart service on boot [M3]
        │   └── LockOverlay.kt                 show and hide lock view [M7]
        └── res/
            ├── layout/lock_overlay.xml        [M7] built to match THEME.md section 7
            ├── values/colors.xml              [M7] same hex values as THEME.md
            ├── drawable/
            │   ├── ic_lock.xml                [M7]
            │   ├── bg_lock_icon_box.xml       [M7]
            │   └── bg_lock_ok_button.xml      [M7]
            └── font/                          [M7] sora_bold.ttf, sora_semibold.ttf, manrope_regular.ttf, manrope_semibold.ttf, manrope_bold.ttf
```

The lock screen is native, so it can appear over other apps. Its colors and fonts must mirror THEME.md exactly.

## 4. `android/` (generated, files we edit)

```
android/
├── app/
│   ├── build.gradle.kts                       [M0] minSdk 26, google-services plugin [M9]
│   ├── google-services.json                   (local) [M9] from your Firebase project
│   ├── google-services.json.example           [M9] committed, explains what to put here
│   └── src/main/
│       ├── AndroidManifest.xml                [M0 to M9] permissions only when a module needs them
│       ├── kotlin/com/safescreen/safescreen/
│       │   └── MainActivity.kt                [M2, M7] app settings channel [M2], lock deep link [M7]
│       └── res/
│           ├── drawable/ic_stat_safescreen.xml [M3] small notification icon
│           ├── drawable/ic_bg_service_small.xml [M3] flutter_background_service small icon
│           ├── values/colors.xml               [M3] notification color (primary teal)
│           └── mipmap-*/ic_launcher.png        [M0] launcher icon from the shield logo
├── key.properties                             (local) signing, git-ignored
└── local.properties                           (local) git-ignored
```

Application id: `com.safescreen.safescreen`.

## 5. `supabase/` (PostgreSQL database and functions)

Database: Supabase PostgreSQL, free tier, 500 MB. Every schema change is a numbered SQL file. Never edit the database by hand without adding the matching file.

```
supabase/
├── config.toml                                (generated by `supabase init`)
├── README.md                                  [M1] how to apply migrations, deploy functions
├── migrations/
│   ├── 0001_profiles_and_roles.sql            [M1] profiles table, role check, sign-up trigger, RLS
│   ├── 0002_pairing_and_links.sql             [M2] pairing_codes, links, create_pairing_code(), claim_pairing_code(), is_parent_of()
│   ├── 0003_devices_apps_usage.sql            [M3] child_devices, installed_apps, usage_daily, screen_stats_daily, RLS
│   ├── 0004_location_points.sql               [M5] location_points, indexes, RLS
│   ├── 0005_app_limits.sql                    [M6] app_limits, RLS, realtime publication
│   ├── 0006_events.sql                        [M7] events table, RLS
│   ├── 0007_chat_messages.sql                 [M8] messages, constraints, indexes, RLS, mark_read(), unread view, realtime publication
│   ├── 0008_push_tokens_and_webhooks.sql      [M9] push_tokens, RLS, database webhooks to the function
│   └── 0009_retention_jobs.sql                [M10] scheduled cleanup: location older than 7 days, old events
└── functions/
    ├── _shared/fcm.ts                         [M9] FCM HTTP v1 helper
    └── send-push/index.ts                     [M9] sends push for new messages and events
```

The FCM service account and any service role key live in Supabase function secrets only, never in files.

## 6. `test/`

```
test/
├── core/
│   ├── time_format_test.dart                  [M0]
│   ├── validators_test.dart                   [M1]
│   ├── profile_test.dart                      [M1]
│   └── redirect_test.dart                     [M1, M2]
├── features/
│   ├── pairing/
│   │   ├── code_format_test.dart              [M2]
│   │   └── pairing_repository_test.dart       [M2]
│   ├── monitoring/
│   │   ├── usage_calc_test.dart               [M3]
│   │   ├── sync_policy_test.dart              [M3]
│   │   └── upload_queue_test.dart             [M3]
│   ├── onboarding_permissions/
│   │   └── permission_state_test.dart         [M3]
│   ├── dashboard/
│   │   ├── week_summary_test.dart             [M4]
│   │   └── dashboard_repository_test.dart     [M4]
│   ├── location/
│   │   ├── location_policy_test.dart          [M5]
│   │   └── location_repository_test.dart      [M5]
│   ├── apps_limits/
│   │   ├── limit_rules_test.dart              [M6]
│   │   └── limits_cache_and_repo_test.dart    [M6]
│   ├── lock/
│   │   ├── lock_decision_test.dart            [M7]
│   │   ├── usage_tracker_test.dart            [M7]
│   │   └── enforcement_loop_test.dart         [M7]
│   └── chat/chat_grouping_test.dart           [M8]
└── widgets/
    ├── shared_widgets_test.dart               [M0] tokens, font scale 1.3
    ├── auth_form_test.dart                    [M1]
    ├── child_enter_code_test.dart             [M2]
    ├── permission_wizard_test.dart            [M3]
    ├── dashboard_widgets_test.dart            [M4]
    ├── location_widgets_test.dart             [M5]
    └── apps_limits_widgets_test.dart          [M6]
```

## 7. `docs/`

```
docs/
├── MASTER_BRIEF.md                            saved by the AI from the master prompt
├── PROGRESS.md                                module table and log, updated after every module
├── PROJECT_STRUCTURE.md                       this file
└── assignment/                                optional: your submission material
    ├── cover_page.pdf
    ├── wireframes_storyboards_mockups.png
    └── mockups/
```

## 8. Where the files you already have go

| File | Place |
|---|---|
| `AGENTS.md` | repository root |
| `THEME.md` | repository root |
| `SKILLS.md` | repository root |
| `.gitignore` | repository root |
| `PROJECT_STRUCTURE.md` | `docs/` |
| `MASTER_PROMPT.md` | not in the repository. Paste it into the AI once. The AI saves its own copy as `docs/MASTER_BRIEF.md` |
| `safescreen-context.md` | do not use it, it is replaced by the files above (it still says Firebase for the database) |
| wireframe, storyboard and mockup image, cover page | `docs/assignment/` |
| Sora and Manrope font files (download from Google Fonts) | `assets/fonts/`: `Sora-SemiBold.ttf`, `Sora-Bold.ttf`, `Manrope-Regular.ttf`, `Manrope-SemiBold.ttf`, `Manrope-Bold.ttf` |

## 9. First setup commands (before module M0)

```
flutter create --platforms=android --org com.safescreen --project-name safescreen safescreen
cd safescreen
supabase init
```

Then copy `AGENTS.md`, `THEME.md`, `SKILLS.md` and `.gitignore` into the root, `PROJECT_STRUCTURE.md` into `docs/`, and the five font files into `assets/fonts/`. The native plugin is created later in M3 with `flutter create --template=plugin --platforms=android --org com.safescreen packages/safescreen_native`.

## 10. Packages by module

Add a package only in the module that needs it.

| Module | Packages |
|---|---|
| M0 | `flutter_riverpod`, `go_router`, `supabase_flutter`, `shared_preferences`, `intl`, dev: `flutter_lints` |
| M2 | `qr_flutter` (show QR), `mobile_scanner` (scan QR) |
| M3 | `flutter_background_service`, `permission_handler`, the local `safescreen_native` plugin |
| M4 | `fl_chart` |
| M5 | `geolocator`, `geocoding`, `flutter_map`, `latlong2` |
| M9 | `firebase_core`, `firebase_messaging` |

## 11. Naming rules

- Files are `snake_case.dart`. One main class per file, and the file name matches the class (`AppLimit` in `app_limit.dart`).
- Suffixes: `_screen.dart` (full screens), `_repository.dart` (Supabase access), `_providers.dart` (Riverpod providers), `_service.dart` or `_loop.dart` (background work). Widgets have no suffix.
- SQL files: four-digit number, underscore, short description, in the order they must run.
- Routes and strings are never typed inside screens. They come from `routes.dart` and `strings.dart`.