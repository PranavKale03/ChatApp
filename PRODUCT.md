# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users
People who already know each other: friends, family, and small teams of colleagues. The same person moves between these on one phone throughout the day. All three contexts are first-class.

## Product Purpose
Private one-to-one messaging. You add someone by the email they registered with and start talking. Success is finding the right person and replying without friction.

## Positioning
Contacts are added deliberately by email. No phone number is needed and no address book is uploaded.

## Capabilities and Constraints
- Works today: email/password and Google sign-in, password reset, email confirmation before first use, account deletion, block, report, add contact by email, one-to-one text and image messages, edit, delete, copy, save image, read receipts, online and last-seen status, emoji, chat background, message notifications on Android (in-app banner, phone notification with Reply and Mark as read), profile editing, geometric avatars, light/dark/automatic theme.
- Reports go to the `reports` collection and are read in the Firebase console. No one is notified of a new one. A blocked person can still see the blocker's profile and online status.
- Notifications while the app is closed need the function in `functions/` deployed to the owner's Firebase project, on the Blaze plan. iOS is not set up.
- Not built: muting one person inside the app (Android's own conversation settings can), group chats, team workspaces or channels, calls, end-to-end encryption, Apple sign-in. Never imply these in the UI or copy.
- Flutter, Android and iOS only. Firebase Auth, Firestore, Storage and Messaging.
- Existing Firestore field names stay compatible. Conversation IDs are the two user IDs in alphabetical order.
- Open: the owner's own Firebase project. The configured project's API key is invalid.
- Android application ID: `com.beyondzero.kinline`, chosen by the user. The iOS bundle ID is still the old one.

## Brand Commitments
- Name: Kinline (replaces "We Chat"). Chosen on the user's delegation; no trademark clearance done.
- Typeface: Figtree, required by the user.
- Icons: Lucide, required by the user.
- Colour: playful and Slack-like. Plum bands with coral, sun, mint and lilac. The light page is pure white and the dark theme uses neutral blacks; neither is tinted with the brand colour. Required by the user.
- Shape: fully rounded throughout, with an iPhone-style frosted tab bar, on Android too. Both required by the user.
- Avatars: people choose from ready-made geometric designs, or use a photo. No drawn humans and no bare initials. Required by the user.
- Android comes first; iOS follows when the user asks.
- The name must feel professional while suiting personal use.

## Evidence on Hand
No users, testimonials, or metrics. Demo conversations are synthetic. Do not fabricate proof.

## Product Principles
- One app for home and work: neither context should feel like a guest.
- The people and their words lead; the interface stays out of the way.
- Every state is honest: sending, failed, empty, offline and unread are all visible.
- Familiar chat conventions beat novelty for any task.
