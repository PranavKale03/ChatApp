---
name: Kinline
description: The familiar messenger with a workspace's energy. Plum bands, bright tiles, geometric faces, fully rounded.
colors:
  band-plum: "#321B47"
  on-band: "#FFFFFF"
  logo-coral: "#F47C6E"
  logo-sun: "#F7BC45"
  violet: "#6C47A6"
  on-violet: "#FFFFFF"
  violet-wash: "#E9E9EC"
  on-violet-wash: "#5B3A94"
  unread: "#C4453B"
  on-unread: "#FFFFFF"
  coral-fill: "#FFCDC4"
  coral-ink: "#8F372E"
  sun-fill: "#FFDF9C"
  sun-ink: "#74500A"
  mint-fill: "#B9E6D2"
  mint-ink: "#1B6146"
  lilac-fill: "#D9CAF8"
  lilac-ink: "#563A8C"
  online: "#2FA57C"
  sheet: "#FFFFFF"
  field: "#F7F7F8"
  recess: "#F0F0F2"
  track: "#E9E9EC"
  ink: "#1C1C1E"
  quiet-ink: "#5F5F66"
  hairline: "#E2E2E5"
  error: "#B3404A"
  error-wash: "#FBE1E1"
  on-error-wash: "#71242C"
  toast: "#321B47"
  on-toast: "#FFFFFF"
  bubble-mine: "#6C47A6"
  on-bubble-mine: "#FFFFFF"
  bubble-theirs: "#F0F0F2"
  on-bubble-theirs: "#1C1C1E"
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
  button-primary: { backgroundColor: "{colors.violet}", textColor: "{colors.on-violet}", typography: "{typography.labelLarge}", rounded: "{rounded.control}", height: "56px" }
  button-outlined: { textColor: "{colors.ink}", typography: "{typography.labelLarge}", rounded: "{rounded.control}", height: "56px" }
  button-text: { textColor: "{colors.violet}", typography: "{typography.labelLarge}", rounded: "{rounded.control}", height: "48px" }
  new-chat-button: { backgroundColor: "{colors.violet}", textColor: "{colors.on-violet}", size: "64px" }
  field: { backgroundColor: "{colors.field}", textColor: "{colors.ink}", typography: "{typography.bodyLarge}", rounded: "{rounded.control}", padding: "16px 24px" }
  filter-tile: { backgroundColor: "{colors.lilac-fill}", textColor: "{colors.lilac-ink}", typography: "{typography.labelMedium}", rounded: "{rounded.bubble}", padding: "12px" }
  settings-card: { backgroundColor: "{colors.field}", rounded: "{rounded.card}" }
  bubble-mine: { backgroundColor: "{colors.bubble-mine}", textColor: "{colors.on-bubble-mine}", typography: "{typography.bodyLarge}", rounded: "{rounded.bubble}", padding: "10px 16px" }
  bubble-theirs: { backgroundColor: "{colors.bubble-theirs}", textColor: "{colors.on-bubble-theirs}", typography: "{typography.bodyLarge}", rounded: "{rounded.bubble}", padding: "10px 16px" }
  tab-bar: { backgroundColor: "{colors.sheet}", textColor: "{colors.quiet-ink}", typography: "{typography.labelSmall}", height: "64px" }
  tab-bar-selected: { backgroundColor: "{colors.violet-wash}", textColor: "{colors.on-violet-wash}" }
---

# Design System: Kinline

## Overview

**Creative North Star: "The Playful Workspace"**

Kinline keeps the messenger layout people already know and gives it a workspace's energy: a deep plum band across the top, a rounded sheet of content below, bright counting tiles and a wall of geometric faces. It refuses pale, corporate chat and stock human avatars. Colour is concentrated. The band, tiles and avatars are vivid; the rows, bubbles and forms between them stay calm so names and words read first.

**Key Characteristics:**
- Plum behind every title, in light and dark.
- Coral, sun, mint and lilac used as pale fill with deep ink of the same hue.
- 80 avatars drawn in code: 16 patterns in 5 colour sets.
- Pills, circles and large radii; Figtree for all text, Lucide for all icons.
- A frosted tab bar with a highlight that slides or is dragged.

**Platform.** Android comes first and is where the design is checked. iOS app icons and launch images still carry the old colours; do not take brand colour from them.

**Where it lives.** Tokens: `lib/core/theme/`. Avatars: `lib/core/avatar/`. Shared parts: `lib/core/widgets/`. In widgets use `context.colors`, `context.text`, `context.chatColors`, `Space`, `Corner` and `Motion`. Sizes here are Flutter logical pixels.

## Colors

Plum and violet carry the brand; four playful tints sort things; neutrals are pure white, black and untinted greys. Frontmatter holds the light set. Values below are light / dark, with the code role in brackets.

### Primary
- **Band** (#321B47 / #1C1C1E; `chatColors.band`): home header, app bars, sign-in header, loading screen. Deep plum in light, neutral near-black in dark. Text on it is `onBand` (#FFFFFF), at 78% for supporting text. The launch screen matches it, following the phone's own light or dark setting.
- **Violet** (#6C47A6 / #CBB0F2; `primary`): filled buttons, New chat, focus borders, unread time, read ticks, chosen avatar, wallpaper and theme.
- **Violet Wash** (#E9E9EC / #3A3A3D; `primaryContainer`): the tab bar's highlight. Neutral grey in both themes; the label on it is violet in light, white in dark.

### Secondary
Tints are `(fill, ink)` pairs on `chatColors`:
- **Lilac** (#D9CAF8, #563A8C / #453563, #DACBF9): All chats, Theme.
- **Coral** (#FFCDC4, #8F372E / #5A302C, #FFC4BB): Unread, Sign out icon.
- **Mint** (#B9E6D2, #1B6146 / #20493A, #ACE5CB): Online.
- **Sun** (#FFDF9C, #74500A / #4F3C14, #FBD98C): Chat background.

### Tertiary
- **Unread** (#C4453B / #FF9C8E; `tertiary`): count badges only. Deeper than the coral tint in light so white digits stay readable.
- **Online** (#2FA57C / #6BD0A8; `chatColors.online`): the presence dot only.
- **Logo Coral** (#F47C6E) and **Logo Sun** (#F7BC45): the mark's two halves, the same in both themes. Its line is plum on light, white on plum or dark.

### Neutral
- **Sheet** (#FFFFFF / #0B0B0C; `surface`): pages. In dark, bottom sheets, dialogs and menus use Recess (#1C1C1E) so they stand off the black.
- **Field** (#F7F7F8 / #161617; `surfaceContainerLow`): form fields and Settings cards.
- **Recess** (#F0F0F2 / #1C1C1E; `surfaceContainer`): loading shapes, photo placeholder.
- **Track** (#E9E9EC / #262628; `surfaceContainerHigh`): avatar picker and other tonal controls.
- **Ink** (#1C1C1E / #F2F2F3; `onSurface`) and **Quiet Ink** (#5F5F66 / #A9A9AE; `onSurfaceVariant`): main and supporting text.
- **Hairline** (#E2E2E5 / #2C2C2F; `outlineVariant`): 1px borders on fields, cards, bottom sheets and outlined buttons.
- **Error** (#B3404A / #F0A5A5; `error`): field errors, Delete, Sign out label. Form errors use `errorContainer` (#FBE1E1 / #57292C).
- **Bubbles**: mine #6C47A6 / #5C3F8F with white text, theirs #F0F0F2 / #262628. Read ticks on your own messages are mint (#B9E6D2).
- **Chat backgrounds**, Plain (default), Sage, Mist, Peach, Rose, Sea: #FFFFFF, #DCEAE2, #DDE6F0, #F3E2D8, #F1DDE3, #D8E8EB / #0B0B0C, #0C1310, #0C1016, #15100D, #150E11, #0B1214.
- **Neutral rule:** the light page is pure white and the dark page near-black. Backgrounds and greys are never tinted with the primary colour; only the light header is plum. Lilac appears only on actions, selection, tiles and the person's own messages.

### Named Rules
**The Matched Ink Rule.** Text and icons on a playful fill use that tint's own ink, never plain grey or black.

**The Presence Green Rule.** A small green dot at an avatar's edge means online and nothing else. The Orbit avatar never has green on its rim: the small dot riding its ring would read as the online dot, so the sun set swaps its colours.

## Typography

**Font:** Figtree, bundled as a variable font, for everything.

### Hierarchy
- **headlineLarge** (700, 30px): auth titles. **headlineMedium** (700, 26px): home tab titles, a contact's name on their profile.
- **titleLarge** (600, 20px): app bars, sheets, empty states; 700 for tile counts. **titleMedium** (600, 17px): names in rows, Settings labels. **titleSmall** (600, 15px): editing and upload status.
- **bodyLarge** (400, 16px): messages, fields, supporting copy. **bodyMedium** (400, 15px): previews, 500 when unread. **bodySmall** (400, 13px): row times, last seen.
- **labelLarge** (600, 16px): buttons; 14px on the People wall. **labelMedium** (600, 13px): tiles, theme options, day labels. **labelSmall** (500, 12px): tab labels, 700 when selected; message times.

### Named Rules
**The Own Size Rule.** Android enlarges small text proportionally more than large text. Size a container from its text's own font size, `scale(fontSize) * factor`, as `PersonTile.heightOf` does. Never pass a larger number, such as the container's height, to `TextScaler.scale`.

**The Shared Row Rule.** Text grows freely by default. Only text sharing a tight row (tab labels, filter tiles, theme options, row times) is capped, at 1.3x.

## Layout

Home tabs use `HomePage`: a plum band (title, optional search) over a sheet with rounded top corners. Pushed screens (`SheetScaffold`) keep the same rounded sheet under a plum app bar, with content starting at the top; a chat's bar is 64px, and someone else's profile sets the avatar across the sheet's top edge. Sign-in puts the logo on the band and five avatars across the sheet's top edge. Page gutters are 16px on home tabs and 24px on forms, profiles and sheets; bubbles sit 12px from the edge. Content stops at 640px, chats at 760px, auth forms at 420px and the tab bar at 440px. Lists reserve room so the floating bar never covers the last row.

## Elevation & Depth

Mostly flat: the band, sheet and tonal fills do the layering. Only floating things cast shadows.
- **Glass (`Glass`; tab bar, composer):** clear enough to see colours move behind it. 16 sigma blur over a saturation boost of 1.6 (dark also dims to 70%, so labels stay readable), a 50% to 40% fill lit from the top, and a hairline rim (black 8%, or white 20% in dark). Its `0 8px 24px` shadow (black 14%, 60% in dark) is cut out under the glass so it can't muddy the glass. Under the tab bar only, the page fades out below it. Labels use `onSurface`; the highlight is `onSurface` at 7% (14% in dark).
- **New chat:** Material elevation 6, 2 when pressed. **Chat background sheet:** elevation 12, because it opens over an undimmed chat.

## Shapes

Fully rounded. Buttons, fields and toasts use 28px, half their height, so one line makes a pill. Cards and the home sheet use 28px, bubbles, filter tiles and menus 22px, bottom sheets 36px. Tab bar and badges are stadiums; avatars and icon buttons are circles.

## Components

### Buttons
One filled 56px button per form (`BusyButton` swaps its label for a spinner), 56px outlined for Google, 48px text for lesser actions. New chat is a 64px violet circle beside the tab bar.

### Inputs
Filled, hairline border, 1.5px violet on focus, error border and message below. Search sits on the band: 14% `onBand` fill, no resting border. The composer floats: no strip or fill behind it, only `Glass` pieces over the messages. Its 52px glass pill (65% fill) holds the photo button, a field that grows to five lines, and the emoji button; the 52px send circle pops in beside it only when there is text. The editing and upload notes open inside the pill, and the emoji panel is a second glass card below it.

### Tiles and cards
Filter tiles (All chats, Unread, Online) hold an icon, bold count and label; the selected one gains a 2px border in the tint's ink. Settings opens with the person: a 104px avatar, name, email, about and a tonal Edit profile button, with no card around them. Below, hairline cards hold the theme picker and rows with 38px tinted icon circles; a row shows its current value before the chevron. The theme picker is three tiny chats (Light, Dark, Auto split on a slant) painted from the real `ChatColors` and the chosen chat background; the selected one gains a 2.5px violet ring.

Someone else's profile: a 128px avatar with a 6px ring in the page colour, name, a status pill (mint with a dot when online, grey with the last-seen time otherwise), a 48px Message button back to the chat, then one `SectionCard` with About, Email (tap to copy, the icon turns to a tick) and the joining date.

### Glass tab bar
Chats, People and Settings, each icon over label, in a 64px stadium with a 4px inset. The highlight springs to the tapped tab, stretches with speed and follows a finger, with a haptic tick per tab.

### Avatars
`PersonAvatar` shows a photo or an `AvatarDesign`. Everyone has a design derived from their ID until they choose; it also covers photo loading and failure. Sizes: 30 beside bubbles, 40 in the chat header, 52 in rows, 96 on the People wall, 120 on your own profile, 128 on someone else's. The presence dot is 27% of the size with a 2px ring in the colour behind it (`backdrop`).

### Message bubbles
Up to 84% of the row, 22px corners. Messages from one person within five minutes form a group: 3px apart, 7px corners where they meet on the sender's side, one 30px avatar and one time on the last bubble. A pending message always shows its state. Groups sit 14px apart; days are separated by a small grey pill. A bubble shrinks to 96% while pressed, and holding it opens its actions. A round arrow button pops up once the newest messages are more than 320px away, and sending returns there.

### Toasts
A pill in the band's plum (raised neutral with a hairline in dark), hugging its text, at the bottom above whatever floats there. A 36px tinted circle leads it: mint tick for done, coral warning for a problem, sun for information. One optional lilac action, such as Undo; with large text it moves below the message. Stays 4s, or 7s with an action or a longer message. Use `context.showMessage(text, tone: ...)`, never a bare `SnackBar`.

### Notifications
**In the app:** `MessageBanner` drops from the top (420ms) when someone writes and their chat isn't on screen: a white card on the plum band (raised neutral with a hairline in dark), 28px corners, 48px avatar, name, two lines of the message, and the logo's halves. It stays 5s; tap to open, push up to dismiss.
**On the phone:** Android's conversation layout, so the avatar leads and the white logo mark sits on a plum badge. One notification per chat, holding its new messages. Never put a second style on top of the phone's own.
**Asking:** a `BrandDialog` with the other person's avatar and a bell that rings once, after the first sent message. The phone's own question follows only a yes.

### Sheets and dialogs
Both repeat the app's own frame. `SheetFrame` puts a tinted icon circle, title and subtitle on the band, and the page rises over it (560ms) while the logo's coral and sun halves unfold in the corner. Open it with `showSheet`; rows are `SheetChoices` of `SectionRow(opens: false)` that settle in. `context.confirm` shows a `BrandDialog`: a 76px picture across the edge of the band, a centred question, and two equal buttons that stack at large text. The action is red unless `isCareful: false`. The page behind is dimmed with plum in light, black in dark.

### Empty states
`EmptyState` always has an `EmptyArt`: a 260x190 scene on a tinted circle, built from avatars, bubbles and logo colours. Pick the scene by meaning: chats, people, caughtUp, asleep, noMatch, safe, disconnected, or hello for one person. A scene assembles in 1.2s, breathes five times, then rests; a tap replays it. With reduced motion it appears finished.

### Careful actions
Report, Block, Sign out and Delete account are red words beside a coral icon circle. Blocking asks first and offers Undo. Deleting an account lists what goes, asks for the password, and ends in a solid red `BusyButton(isCareful: true)`. Solid red appears only on the button that does the irreversible or serious thing.

### Opening and intro
`Opening` continues from the phone's launch screen: the logo starts at the same 123px, shrinks to 60px as the name opens beside it (1.1s with a pause to read), then the app rises over it like a sheet (560ms). It plays on every cold start, and with reduced motion it goes straight to the app. `IntroScreen` shows once, before the first sign-in: a picture on the band, a still sheet below for the words, dots, Next and Skip. Three pages: people, adding by email, look (with the real theme picker). Pictures are drawn from avatars, tints and bubbles, and name only what the app can do.

### Motion
`Motion.quick` 160ms for small state changes, `standard` 240ms for tabs, bubbles and switches, `expressive` 420ms for icon turns, list settling and theme fades, all on `easeOutQuart`. The logo assembles in 900ms, in the app and on Android 12+ launch; tap an animated logo to replay it. Rows settle in 35ms apart on first load only. Avatars fly between screens. In-app motion stops when the phone asks to remove animations.

## Do's and Don'ts

### Do:
- **Do** take every colour from `AppColors` or `ChatColors`, and add light and dark together.
- **Do** wrap durations in `Motion.of(context, ...)` and check `disableAnimationsOf` for springs, controllers and heroes.
- **Do** give unread and delivery states a word or screen-reader label as well as a colour.
- **Do** keep touch targets at least 48px.
- **Do** check new screens on Android, in both themes and at the largest text size.

### Don't:
- **Don't** use drawn humans or bare initials as avatars.
- **Don't** mix in Material or Cupertino icons, or a second typeface.
