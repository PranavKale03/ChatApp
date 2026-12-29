---
name: Kinline
description: The familiar messenger, made quiet. Soft blue, low glare, fully rounded.
colors:
  muted-blue: "#4A6CB0"
  on-muted-blue: "#FFFFFF"
  blue-wash: "#DDE7FA"
  on-blue-wash: "#27426F"
  soft-half: "#8FAEE3"
  paper: "#FBFCFE"
  lifted-white: "#FFFFFF"
  field: "#F5F7FB"
  recess: "#EFF3F9"
  track: "#E9EEF6"
  ink: "#202B3E"
  quiet-ink: "#59667C"
  hairline: "#DCE3EE"
  alert: "#A8464A"
  alert-wash: "#F8E2E2"
  on-alert-wash: "#6E2A2E"
  toast: "#2C3850"
  on-toast: "#F2F5FA"
  bubble-mine: "#D9E5FB"
  on-bubble-mine: "#22365A"
  bubble-theirs: "#FFFFFF"
  on-bubble-theirs: "#202B3E"
  online: "#4F9B7C"
  dark-muted-blue: "#A6BEEC"
  dark-on-muted-blue: "#182A4A"
  dark-blue-wash: "#30456C"
  dark-on-blue-wash: "#DDE7FA"
  dark-soft-half: "#6483BD"
  dark-paper: "#141A24"
  dark-field: "#19202C"
  dark-recess: "#1E2633"
  dark-lifted: "#253040"
  dark-ink: "#E3E9F2"
  dark-quiet-ink: "#A3AFC2"
  dark-hairline: "#2D3849"
  dark-alert: "#E9A6A6"
  dark-alert-wash: "#57292C"
  dark-on-alert-wash: "#F8DCDC"
  dark-toast: "#DFE6F1"
  dark-on-toast: "#202B3E"
  dark-bubble-mine: "#30456C"
  dark-on-bubble-mine: "#E4ECFB"
  dark-bubble-theirs: "#253040"
  dark-on-bubble-theirs: "#E3E9F2"
  dark-online: "#7CC5A6"
typography:
  headlineLarge: { fontFamily: "Figtree", fontSize: "30px", fontWeight: 700, lineHeight: 1.2, letterSpacing: "-0.6px" }
  headlineMedium: { fontFamily: "Figtree", fontSize: "26px", fontWeight: 700, lineHeight: 1.2, letterSpacing: "-0.5px" }
  titleLarge: { fontFamily: "Figtree", fontSize: "20px", fontWeight: 600, lineHeight: 1.3, letterSpacing: "-0.2px" }
  titleMedium: { fontFamily: "Figtree", fontSize: "17px", fontWeight: 600, lineHeight: 1.3, letterSpacing: "-0.1px" }
  titleSmall: { fontFamily: "Figtree", fontSize: "15px", fontWeight: 600, lineHeight: 1.35, letterSpacing: "0px" }
  bodyLarge: { fontFamily: "Figtree", fontSize: "16px", fontWeight: 400, lineHeight: 1.4, letterSpacing: "0px" }
  bodyMedium: { fontFamily: "Figtree", fontSize: "15px", fontWeight: 400, lineHeight: 1.4, letterSpacing: "0px" }
  bodySmall: { fontFamily: "Figtree", fontSize: "13px", fontWeight: 400, lineHeight: 1.35, letterSpacing: "0px" }
  labelLarge: { fontFamily: "Figtree", fontSize: "16px", fontWeight: 600, lineHeight: 1.2, letterSpacing: "0px" }
  labelMedium: { fontFamily: "Figtree", fontSize: "13px", fontWeight: 600, lineHeight: 1.2, letterSpacing: "0px" }
  labelSmall: { fontFamily: "Figtree", fontSize: "12px", fontWeight: 500, lineHeight: 1.2, letterSpacing: "0px" }
rounded:
  bubble: "22px"
  control: "28px"
  card: "28px"
  sheet: "36px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
  xxl: "32px"
  xxxl: "48px"
components:
  button-primary:
    backgroundColor: "{colors.muted-blue}"
    textColor: "{colors.on-muted-blue}"
    typography: "{typography.labelLarge}"
    rounded: "{rounded.control}"
    height: "56px"
  button-outlined:
    textColor: "{colors.ink}"
    typography: "{typography.labelLarge}"
    rounded: "{rounded.control}"
    height: "56px"
  button-text:
    textColor: "{colors.muted-blue}"
    typography: "{typography.labelLarge}"
    rounded: "{rounded.control}"
    height: "48px"
  field:
    backgroundColor: "{colors.field}"
    textColor: "{colors.ink}"
    typography: "{typography.bodyLarge}"
    rounded: "{rounded.control}"
    padding: "16px 24px"
  settings-card:
    backgroundColor: "{colors.field}"
    rounded: "{rounded.card}"
  bubble-mine:
    backgroundColor: "{colors.bubble-mine}"
    textColor: "{colors.on-bubble-mine}"
    typography: "{typography.bodyLarge}"
    rounded: "{rounded.bubble}"
    padding: "10px 16px"
  bubble-theirs:
    backgroundColor: "{colors.bubble-theirs}"
    textColor: "{colors.on-bubble-theirs}"
    typography: "{typography.bodyLarge}"
    rounded: "{rounded.bubble}"
    padding: "10px 16px"
  floating-nav:
    backgroundColor: "{colors.lifted-white}"
    height: "68px"
  new-chat-button:
    backgroundColor: "{colors.muted-blue}"
    textColor: "{colors.on-muted-blue}"
    size: "68px"
  theme-switch:
    backgroundColor: "{colors.track}"
    padding: "4px"
  theme-switch-selected:
    backgroundColor: "{colors.muted-blue}"
    textColor: "{colors.on-muted-blue}"
    typography: "{typography.labelMedium}"
    height: "48px"
---

# Design System: Kinline

## Overview

**Creative North Star: "The Quiet Messenger"**

Kinline is the messenger people already know how to use, with the volume turned down. Blue-tinted near-white or charcoal-navy grounds, one muted blue, and rounded shapes leave people's words and faces as the most noticeable things on screen.

Layout stays conventional: a list by recency, bubbles left and right, a composer at the bottom. Character comes from softness, a consistent tint for each person, and a few small movements. It refuses saturated brand green and slabs of blue.

**Key Characteristics:**
- One muted blue marks actions, selection, unread and read.
- Every person without a photo has a pastel tint that follows them everywhere.
- Pills, circles and generously rounded cards; no square corners on controls.
- Figtree for all text, Lucide for all icons.
- Light and dark are designed as a pair, with Light, Dark and Auto in Settings.
- Motion is brief, and explains where something came from.

**Where it lives.** Values: `lib/core/theme/app_colors.dart` and `lib/core/theme/app_theme.dart`. Shared parts: `lib/core/widgets/`. In widgets use `context.colors`, `context.text` and `context.chatColors`, plus `Space`, `Corner` and `Motion`. Sizes here are Flutter logical pixels.

## Colors

Cool, low-glare neutrals with a single muted blue; pastels belong to people and chat backgrounds. Names below map to the code role in brackets. Every light token used in the UI has a `dark-` partner.

### Primary
- **Muted Blue** (#4A6CB0 light, #A6BEEC dark; `primary`): filled buttons, New chat, unread badge and time, read ticks, focused field border, selected theme.
- **Blue Wash** (#DDE7FA light, #30456C dark; `primaryContainer`): the selected tab's indicator.
- **Soft Half** (#8FAEE3 light, #6483BD dark): the lower half of the logo only.

### Neutral
- **Paper** (#FBFCFE light, #141A24 dark; `surface`): pages, app bars, sheets, dialogs, composer.
- **Field** (#F5F7FB light, #19202C dark; `surfaceContainerLow`): form fields, search, Settings cards.
- **Recess** (#EFF3F9 light, #1E2633 dark; `surfaceContainer`): composer field, loading shapes, photo placeholder.
- **Track** (#E9EEF6 light, #253040 dark; `surfaceContainerHigh`): theme switch track.
- **Lifted White** (#FFFFFF, `surfaceContainerLowest`) in light and **Dark Lifted** (#253040, `surfaceContainerHigh`) in dark: the floating bar.
- **Ink** (#202B3E light, #E3E9F2 dark; `onSurface`) and **Quiet Ink** (#59667C light, #A3AFC2 dark; `onSurfaceVariant`): primary and supporting text.
- **Hairline** (#DCE3EE light, #2D3849 dark; `outlineVariant`): 1px borders on fields, cards and the floating bar.

### Status
- **Alert** (#A8464A light, #E9A6A6 dark; `error`): destructive actions and field errors. Form-level errors sit on Alert Wash.
- **Online** (#4F9B7C light, #7CC5A6 dark; `chatColors.online`): the presence dot. The conversation header and profile also say it in words.

### Chat
- **Mine** (#D9E5FB light, #30456C dark) and **Theirs** (#FFFFFF light, #253040 dark): bubble fills, each with its own ink.
- **Person tints**, fill / ink, chosen from the user ID by `chatColors.avatarFor(id)`:

| | Light | Dark |
|---|---|---|
| Blue | #DDE7FA / #3A5891 | #2C3D5E / #BCD0F5 |
| Green | #DCEFE6 / #2F6B53 | #274539 / #ADDCC7 |
| Violet | #E9E3F7 / #61509A | #3B3456 / #D2C6F3 |
| Peach | #FBE6DC / #8F4F33 | #4E352A / #F2C6B0 |
| Rose | #F8E1E8 / #914560 | #4B2F39 / #F0BFCE |
| Teal | #D9EEF2 / #27687A | #24424A / #AEDAE4 |

- **Chat backgrounds**, chosen by the person and saved by position, so keep the order. Mist is the default:

| | Mist | Sage | Lilac | Peach | Rose | Sea |
|---|---|---|---|---|---|---|
| Light | #F0F4FA | #EAF4EF | #F1EDF9 | #FBF0EA | #FAEDF1 | #E8F3F5 |
| Dark | #10151E | #111A17 | #17141F | #1C1613 | #1C1418 | #10191C |

### Named Rules
**The One Blue Rule.** Muted Blue is the only accent. If something is blue, it can be acted on, is selected, or reports unread or read.

**The Same Person, Same Tint Rule.** Never pick an avatar colour by hand or by list position. Use `PersonAvatar`.

**The Pair Rule.** A new colour is added to the light and dark sets together. Body text keeps at least 4.5:1 on its ground, including all six chat backgrounds.

## Typography

**Font:** Figtree, bundled as a variable font (`assets/fonts/Figtree.ttf`). One family, with hierarchy from size and weight.

### Hierarchy
- **headlineLarge** (700, 30px, 1.2): sign-in, sign-up and reset titles.
- **headlineMedium** (700, 26px, 1.2): tab titles, the wordmark, a contact's name on their profile.
- **titleLarge** (600, 20px, 1.3): app bars, sheet titles, dialogs, empty states.
- **titleMedium** (600, 17px, 1.3): names in rows, Settings rows, avatar initials (sized to 36% of the avatar).
- **titleSmall** (600, 15px, 1.35): the composer's editing and sending strip.
- **bodyLarge** (400, 16px, 1.4): messages, fields, explanations.
- **bodyMedium** (400, 15px, 1.4): message previews, secondary lines, snackbars.
- **bodySmall** (400, 13px, 1.35): list times, last seen, fact labels.
- **labelLarge** (600, 16px, 1.2): buttons.
- **labelMedium** (600, 13px, 1.2): theme options, day labels, background names.
- **labelSmall** (500, 12px, 1.2): message times, tab labels, badges.

### Named Rules
**The Unread Weight Rule.** An unread row gains weight and colour: preview to 500 in Ink, time to 600 in Muted Blue. The name does not change.

**The Text Grows Rule.** Layouts follow the phone's text size. Only the row time and theme options are capped, at 1.3x, because they share one line; avatar initials do not scale.

## Layout

One centred column on every device; phones and tablets share the same layout. Width caps: 640 for lists, Settings, profiles and sheets; 760 for conversations; 420 for sign-in forms; 440 for the floating bar with its New chat button; 320 for empty states.

- Spacing uses `Space` (4, 8, 12, 16, 24, 32, 48). Page titles and forms sit 24 from the edge; search, cards and the floating bar sit 16.
- List rows: 52px avatar, 14px gap, 12px vertical padding, no dividers.
- Bubbles take up to 80% of the column. Messages from one person less than five minutes apart sit 3px apart; groups sit 12px apart.
- Home content runs behind the floating bar. Pad the end of a scrolling list with `MediaQuery.paddingOf(context).bottom` so the last row clears it.
- Touch targets are at least 48px.

## Elevation & Depth

Depth is tonal. Cards, fields and bubbles have no shadow; fill and a hairline separate them. App bars do not tint or lift on scroll.

**Shadow Vocabulary**
- **Floating** (Material elevation 6): the bottom bar (shadow at 40%, plus a hairline) and the New chat button.
- **Sheet over chat** (Material elevation 12): the background picker, which leaves the chat undimmed as a live preview.

### Named Rules
**The Only Floating Thing Rule.** On home, only the bottom bar and its New chat button cast a shadow. In both themes the bar is lighter than the page.

## Shapes

Everything is rounded, scaled to size: circles for avatars, New chat and Send; stadium shapes for the bar, badge and theme switch; 28px for fields, buttons and cards; 22px for bubbles and menus; 36px for the top of sheets. Bubbles keep four equal corners and have no tail; side and colour identify the sender.

- `Corner.control` is half the 56px height of a field or button, so one line is a full pill and a multi-line field keeps the same corner.
- The composer field is 24px, half its 48px height.
- Row press highlights are 38px, half the row's 76px height.

**The mark** is a K: one upright line with two halves opening from it, two people meeting on one line. The line and upper half are Muted Blue, the lower half Soft Half. The shape is drawn in three places that must change together: `assets/brand/logo.svg`, `lib/core/widgets/app_logo.dart`, and the Android launch drawables in `android/app/src/main/res/`. The app icons and iOS launch images are exported rasters of it.

**Icons** are Lucide only, at default stroke: 24px by default, 22px in the bar and Settings rows, 18px in the theme switch, 15px for message status. Back is an arrow on Android and a chevron on iOS.

## Components

### Buttons
Full pills, calm and large.
- **Primary** (`FilledButton`, `BusyButton`): Muted Blue, 56px tall. `BusyButton` is full width, swaps its label for a spinner and disables itself while working.
- **Outlined:** hairline border, Ink label. Used for Google sign-in.
- **Text:** 48px tall. Alert colour when destructive.
- **Send:** 48px circle. Rests at 88% scale and disabled until there is text; the arrow becomes a check while editing.

### Inputs
Filled with Field, 1px hairline, 24px side padding. Focus is a 1.5px Muted Blue border; errors use Alert with the message below. Search adds a leading icon and a clear button. The composer field is borderless on Recess and grows to five lines.

### Floating navigation
A 68px stadium with Chats, People and Settings, 12px from a 68px New chat circle. The selected tab has a Blue Wash indicator, a bold label and an icon that turns into place. Chats shows the number of unread chats.

### Person avatar
Photo or initials on the person's tint. 40px in the conversation header, 52px in rows, 60px in Settings, 80px in an empty chat, 120px on profiles. The presence dot is 27% of the size with a 2px Paper ring.

### List row
Name and time above preview and unread badge. The badge is 22px, grows with text size, and stops at 99+.

### Message bubble
10px by 16px padding, time and status on the last line when they fit. Own messages show a clock (sending), one check (sent) or two checks in Muted Blue (read). Long press opens the actions sheet.

### Settings card and theme switch
Cards are Field with a hairline and 28px corners. The theme switch is a three-part pill whose Muted Blue thumb slides between Light, Dark and Auto.

### Sheets, menus and messages
Sheets carry a drag handle and hold short tasks: new chat, message actions, photo source, chat background. Dialogs are only for confirming a delete. Snackbars float as inverse pills.

### Empty, loading and error states
`EmptyState` gives a title, one sentence and usually an action. Lists load as still placeholder shapes, with no shimmer.

### Motion
Everything decelerates on `Motion.curve` (ease-out quart) unless the platform owns the movement. `quick` is 160ms for feedback, `standard` 240ms for changes of state, `expressive` 420ms for the few movements meant to be noticed.

- **Logo assembly** (900ms): the line grows from its centre, then the halves unfold from where they meet it. Plays on sign-in, the Chats title and empty chat lists; tap to replay. Android 12 and later play the same stages at launch. Other launch screens are still.
- **Photo flight:** `PersonAvatar(travels: true)` moves between list, chat and profile. Only the visible tab may take part, through `HeroMode`.
- **Tab glide:** 24px from the side the tab sits on, 240ms.
- **Select turn:** an icon turns and grows from 80% when selected, 420ms. The gear turns a quarter, other tabs 0.04 of a turn, theme icons 0.12.
- **Settle in:** rows rise 14px and fade, 35ms apart, for the first nine beats. First load only; never on search or scroll.
- **Message arrival:** a new message grows from 85% at its sender's bottom corner, 240ms. History appears at once.

### Named Rules
**The Reduced Motion Rule.** Pass every duration through `Motion.of(context, ...)`. Code that drives its own controller checks `MediaQuery.disableAnimationsOf` first.

**The Once Rule.** Entrance motion plays when something is new. Scrolling, searching and returning never replay it.

## Do's and Don'ts

### Do:
- **Do** take colours, text styles, spacing, corners and durations from the theme files. A new shade goes there first.
- **Do** check light, dark and large text for every new screen.
- **Do** give status words as well as colour: "Online", "Sent", "Read", "Sending".
- **Do** build people rows from `ContactRow` and `PersonAvatar`, so tint, presence and photo flight come with them.
- **Do** give every icon button a tooltip.
- **Do** cap new full-page content at 640 on tablets.

### Don't:
- **Don't** use Material `Icons` or Cupertino icons. Lucide only.
- **Don't** add a second accent colour. Pastels are for people and chat backgrounds.
- **Don't** fill headers or whole screens with Muted Blue.
- **Don't** put shadows on cards, rows, fields or bubbles.
- **Don't** add looping or decorative motion. Progress spinners are the only thing that repeats.
- **Don't** use black and white outside the full-screen photo viewer, except white as a named token.
