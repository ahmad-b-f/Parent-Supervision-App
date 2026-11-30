# THEME.md: SafeScreen design system

This is the only allowed visual design for SafeScreen. It comes from the approved mockups. Every screen, including future ones, must use exactly these tokens. Do not invent colors, fonts, radii or styles. If something is missing here, ask the user instead of choosing.

## 1. Brand feeling

Calm, trustworthy, family-friendly. Deep teal as the base, one amber accent for attention. Soft rounded cards on a light mist background. Clear hierarchy: one big number or title, then supporting content, then one primary action.

## 2. Colors

All colors are defined once in `lib/core/theme/app_colors.dart`. Widgets never write a hex value.

| Token | Hex | Use |
|---|---|---|
| `primary` | `#0E7C7B` | primary buttons, active icons, toggles on, links, own chat bubbles |
| `primaryDeep` | `#0C3B39` | hero cards, lock screen background, splash, dark headers |
| `primaryDark` | `#0A5E5D` | text on tint backgrounds, small positive numbers |
| `primaryTint` | `#DDEFEC` | selected card background, online badge, map placeholder |
| `chartMuted` | `#3F7774` | inactive bars in charts on deep teal |
| `accent` | `#F2A541` | highlights, today's bar, lock icon, warnings, tagline |
| `danger` | `#C2415A` | errors, limit exceeded, destructive actions |
| `background` | `#F4F7F6` | screen background |
| `backdrop` | `#EEF2F1` | area outside the phone frame in presentations only |
| `surface` | `#FFFFFF` | cards, inputs, sheets, bottom bar |
| `ink` | `#12302E` | main text |
| `inkSoft` | `#3E5A57` | secondary text on tint |
| `muted` | `#5B7370` | labels, captions, inactive icons |
| `line` | `#E1E9E7` | dividers, progress track, segmented control background |
| `lineStrong` | `#D3DEDC` | input borders, outlined card borders |
| `off` | `#C9D6D3` | toggle off, disabled fill |
| `onDark` | `#F3F1EA` | text on deep teal |
| `onDarkSoft` | `#C5DAD5` | secondary text on deep teal |
| `onDarkMuted` | `#9DBDB7` | captions on deep teal |

App avatar tile colors (used when the real app icon is not available; pick by hashing the package name): `#C2415A`, `#2E8B57`, `#3B6FB6`, `#7A4FB0`, `#0E7C7B`.

Rules:
- No other colors. No gradients. No colored shadows. No pure black (`#000000`).
- Status meaning is fixed: teal = on/ok, amber = approaching limit or caution, coral = exceeded or error, grey = off.
- Contrast: body text must meet 4.5:1. Never put amber text on white. Amber is used on deep teal or as a fill.

## 3. Typography

Fonts, bundled in `assets/fonts` and declared in `pubspec.yaml`:

- **Sora** (weights 600, 700): titles, big numbers, buttons.
- **Manrope** (weights 400, 600, 700): body text, labels, inputs, lists, chat.

No other font family anywhere, including default Roboto.

| Style token | Font | Size | Weight | Use |
|---|---|---|---|---|
| `display` | Sora | 38 | 700 | big screen time number |
| `title` | Sora | 22 | 700 | screen titles |
| `titleSmall` | Sora | 20 | 700 | app bar title, sub titles |
| `heading` | Sora | 16 | 700 | section headings |
| `button` | Sora | 16 | 600 | button labels |
| `bodyL` | Manrope | 16 | 600 | list item titles, current app name |
| `body` | Manrope | 14 | 400 / 600 | body text, chat messages |
| `label` | Manrope | 13 | 700 | field labels, small headings |
| `caption` | Manrope | 12 | 400 / 600 | helper text, time, "Seen" |
| `tiny` | Manrope | 11 | 600 | tab labels, chart axis labels |

Line height about 1.4 to 1.5 for body text. Sentence case everywhere (no ALL CAPS except the tiny spaced section labels in presentations). Text must scale with the system font size up to 1.3x without clipping.

## 4. Spacing, radius, size

Spacing scale (dp), defined in `app_space.dart`: `4, 8, 12, 14, 16, 18, 22, 24, 32`.
Screen horizontal padding: 18. Gap between cards: 14. Gap inside cards: 12.

| Element | Value |
|---|---|
| Large card / hero card radius | 22 |
| List card radius | 18 |
| Button radius | 16 |
| Input radius | 14 |
| Small tile (app icon) radius | 10 to 12 |
| Chip / badge radius | 20 |
| Segmented control radius | 14 (inner 11) |
| Primary button height | 54 |
| Input height | 48 |
| Bottom navigation height | 68 |
| Minimum touch target | 48 x 48 |
| App avatar size | 34 in lists, 42 to 44 in cards |
| Progress bar | height 6 to 8, fully rounded |
| Day circle | 36 |
| Toggle | 46 x 26, knob 20 |

Cards have no shadow by default. Separation comes from white on mist. If elevation is unavoidable (bottom sheet), use a very soft shadow in `ink` at 8% opacity.

## 5. Components

**Primary button.** `primary` fill, white text, `button` style, radius 16, height 54, full width. One per screen. Pressed state darkens slightly. Disabled: `off` fill, `muted` text. Loading: small white spinner replaces the label, size stays the same.

**Secondary button.** Transparent, 1.5 px `lineStrong` border, `ink` text, same size. **Text button:** `primary` text, bold 13 to 14.

**Danger button.** `danger` fill, white text. Only for destructive confirmations (remove child, sign out of all).

**Text field.** Label above in `label` style, field height 48, `surface` fill, 1.5 px `lineStrong` border, radius 14, 16 px side padding. Focus: 2 px `primary` border. Error: `danger` border and a `caption` message in `danger` below. Placeholder in `muted`.

**Segmented control** (Sign up / Log in). `line` background, radius 14, 4 px padding. Selected segment `surface` with `ink` bold text. Unselected `muted`.

**Role cards** (Parent / Child). 2 columns, radius 18, 2 px border. Selected: `primary` border and `primaryTint` fill. Unselected: `lineStrong` border and `surface` fill. Icon 30, title `heading`, description `caption`.

**Hero card** (screen time). `primaryDeep` fill, radius 22, padding 18, `onDark` text, `display` number, today's bar in `accent`, other bars `chartMuted`, day labels `onDarkMuted` in `tiny`.

**Standard card.** `surface`, radius 22 (or 18 in lists), padding 14 to 16.

**List row.** App avatar (34) + name in `body` bold + thin progress bar + trailing time in `body` bold, right aligned. Rows separated by 1 px `line`.

**Progress bar.** Track `line`, fill `primary`. At 90 percent of a limit or more the fill becomes `accent`. At 100 percent it becomes `danger`.

**Toggle.** On: `primary` track, white knob right. Off: `off` track, white knob left.

**Day circles.** 36 dp. Selected: `primary` fill, white bold 13. Unselected: `line` fill, `inkSoft` text.

**Online badge.** `primaryTint` fill, `primaryDark` bold 12.5 text, 8 px `primary` dot, radius 20.

**Bottom navigation.** Height 68, `surface`, 1 px `line` top border. Icons 24, outline style, stroke about 1.8. Active: `primary` icon and bold `tiny` label. Inactive: `muted`. Parent tabs: Home, Apps, Location, Chat, Settings. Child tabs: Home, Chat, Settings. The Chat tab shows an unread count badge: `danger` circle, white bold 10 text, min 16 dp.

**App bar.** Transparent on `background`, back button as a 40 dp white circle with an `ink` chevron, title in `titleSmall`, optional `caption` subtitle in `muted`. No elevation, no tint on scroll.

**Info banner on dark.** `primaryDeep` fill, radius 18, amber outline icon 30, text in `onDarkSoft` 13.

**Snackbar.** `ink` background, `onDark` text, radius 14, floating.

**Dialog / bottom sheet.** `surface`, radius 22 (top corners for sheets), title `heading`, actions as primary and text buttons.

**Empty state.** Centered outline icon 48 in `off`, `heading` title, `body` message in `muted`, optional one primary button.

**Loading.** Skeleton blocks in `line` with radius matching the real element (no spinner on full screens except initial app start). Inline spinner `primary`, stroke 2.5.

## 6. Chat

- Own messages: `primary` bubble, white `body` text, radius 18 with the bottom-right corner 4.
- Other person's messages: `surface` bubble, 1 px `lineStrong` border, `ink` text, radius 18 with the bottom-left corner 4.
- Maximum bubble width 78 percent of the screen. Padding 10 vertical, 14 horizontal. 4 dp gap between consecutive bubbles of the same sender, 12 dp between different senders.
- Time in `caption` `muted` (on own bubbles, white at 80 percent) under the text. "Seen" in `caption` under the last own message only.
- Day separators: centered `caption` in `muted` on a `line` pill.
- Composer: `surface` bar with a top `line` border, text field pill (radius 24, height 48, `background` fill) and a 48 dp circular send button in `primary` with a white send icon. Disabled (empty) send button uses `off`.
- Header shows the other person's name in `titleSmall` and an online badge or "Last seen" in `caption`.

## 7. Lock screen (child)

Full screen `primaryDeep` background. Centered: 96 dp rounded square in `primary` with an `accent` outline lock icon, then "Time's up!" in Sora 700 32 `onDark`, then a `body` message in `onDarkSoft` such as "You have used your daily time for YouTube." Then one `primary` button "OK" (sends the child to the home screen). A text link "Ask for more time" in `accent` bold opens the chat with the parent. No close button, no back action.

## 8. Responsive rules

- Design in dp with flexible layouts (`Expanded`, `Flexible`, `Wrap`, `LayoutBuilder`). No fixed screen widths or heights for layout.
- Reference phone: 390 x 844. Must work from 320 dp wide to 600 dp and above.
- Under 600 dp: single column, 18 dp side padding.
- 600 dp and above (tablets, large foldables): center the content with a maximum width of 600 and keep the same single column. Bottom navigation stays at the bottom.
- Always use `SafeArea`. Screens with inputs scroll and resize for the keyboard. Nothing is hidden behind the keyboard or the navigation bar.
- Long text wraps or ellipsizes. Numbers and names never overflow cards. Test at font scale 1.3.
- Landscape must not overflow. Scrollable content is acceptable.

## 9. Icons and imagery

- One outline icon family with rounded caps and about 1.8 stroke, used everywhere (Lucide via `lucide_icons_flutter` if available on pub.dev, otherwise `material_symbols_icons` outlined, weight 400). Do not mix families. Do not use filled default Material icons.
- Icons are 24 dp in navigation and lists, 30 dp on cards, 48 dp in empty states.
- App logo: amber shield with a check mark inside a `primary` rounded square (112 dp on the splash, 64 dp on auth).
- No stock photos, no illustrations, no emojis anywhere in the UI.
- Motion: short and calm, 150 to 250 ms, ease-in-out. No bouncing or long animations.

## 10. Flutter implementation rules

- `ThemeData` is built in `lib/core/theme/app_theme.dart` from an explicit `ColorScheme` made of the tokens above. **Never** `ColorScheme.fromSeed`. `useMaterial3: true` is allowed. Force light theme (`ThemeMode.light`). No dark theme in v1.
- Text styles come from `AppText` only. Colors from `AppColors` only. Spacing and radii from `AppSpace` and `AppRadius` only.
- Build shared widgets once in `lib/core/widgets` (`PrimaryButton`, `AppField`, `AppCard`, `HeroCard`, `AppListRow`, `AppToggle`, `DayCircles`, `OnlineBadge`, `AppBottomNav`, `AppAvatar`, `EmptyState`, `ChatBubble`, `UsageBar`) and reuse them. Screens must not restyle them.
- A review rule: if a widget file contains `Color(0x`, `Colors.`, a raw `fontSize`, a raw `fontFamily` or a raw `BorderRadius.circular(` number, it fails the review.

Starting point for `app_colors.dart`:

```dart
import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF0E7C7B);
  static const primaryDeep = Color(0xFF0C3B39);
  static const primaryDark = Color(0xFF0A5E5D);
  static const primaryTint = Color(0xFFDDEFEC);
  static const chartMuted = Color(0xFF3F7774);
  static const accent = Color(0xFFF2A541);
  static const danger = Color(0xFFC2415A);
  static const background = Color(0xFFF4F7F6);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF12302E);
  static const inkSoft = Color(0xFF3E5A57);
  static const muted = Color(0xFF5B7370);
  static const line = Color(0xFFE1E9E7);
  static const lineStrong = Color(0xFFD3DEDC);
  static const off = Color(0xFFC9D6D3);
  static const onDark = Color(0xFFF3F1EA);
  static const onDarkSoft = Color(0xFFC5DAD5);
  static const onDarkMuted = Color(0xFF9DBDB7);
  static const avatars = [
    Color(0xFFC2415A),
    Color(0xFF2E8B57),
    Color(0xFF3B6FB6),
    Color(0xFF7A4FB0),
    Color(0xFF0E7C7B),
  ];
}
```