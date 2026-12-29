# Kinline

Private one-to-one messaging for friends, family and small teams. You add people by email, with no phone number and no address book upload.

Built with Flutter for Android and iOS, on Firebase Auth, Firestore, Storage and Messaging.

## Run it locally

You need Flutter 3.47 or newer, Node.js and Java. No Firebase account is needed, because this uses local emulators.

```sh
# 1. Start the local Firebase emulators and leave them running
npx firebase-tools@14 emulators:start --project wechat-24b14 --only auth,firestore,storage

# 2. In a second terminal, add demo people and chats
dart run tool/seed_emulators.dart

# 3. Run the app
flutter run --dart-define=USE_EMULATORS=true
```

Sign in with `demo@example.com` / `demo1234`. If you delete the demo account, run step 2 again to bring it back. Demo data disappears when the emulators stop. Google sign-in needs a real Firebase project.

### Try the demo on a phone

The phone and this computer must be on the same Wi-Fi. Anyone on that network can reach the demo data while it is shared.

```sh
# With the emulators running and filled, using this computer's Wi-Fi address
node tool/share_emulators.mjs 192.168.1.20
flutter build apk --profile --dart-define=USE_EMULATORS=true --dart-define=EMULATOR_HOST=192.168.1.20
```

Local Firebase sends no email. After creating an account, open `http://192.168.1.20:9090` on the phone for the confirmation link.

The same page has a button that sends the demo account a message. The demo has no server that can wake a phone, so its notifications work only for about 10 seconds after you leave the app.

This makes a separate app called Kinline Demo. Release builds never use the emulators.

## Connect a Firebase project

1. Create a project and turn on Email/Password and Google sign-in, Firestore, Storage and Cloud Messaging.
2. Register an Android app with the ID `com.beyondzero.kinline`. For iOS, set your bundle ID in the Runner target in Xcode first.
3. Run `flutterfire configure`, which writes `lib/firebase_options.dart` and `android/app/google-services.json`, then set the iOS URL scheme in `ios/Runner/Info.plist` to the new reversed client ID.
4. Publish the security rules: `npx firebase-tools@14 deploy --only firestore:rules,storage`. Publish them together with an app update, because they refuse accounts whose email isn't confirmed.
5. Turn on message notifications. The project must be on the Blaze plan, which needs a card but has a free monthly allowance.

   ```sh
   cd functions && npm install && cd ..
   npx firebase-tools@14 deploy --only functions
   ```

   If your Firestore database is outside the United States, first add its region to the options in `functions/index.js`, for example `region: 'asia-south1'`.

Reports from the app are saved in the `reports` collection in Firestore. Check it in the Firebase console, because nothing announces a new one.

## Notifications

- **App open:** `HomeShell` shows a `MessageBanner` from the live chat list. The chat on screen never announces itself.
- **App closed or in the background:** `functions/index.js` runs for each new message and pushes to the phones in `users/{id}/devices`. `lib/app/background.dart` receives it without opening the app, and `ChatTray` draws the notification with the sender's avatar, Reply and Mark as read.
- **Permission:** asked for after the first message someone sends, and kept under Settings > Notifications.
- **iOS:** not set up yet. It needs an Apple push key and its own notification payload.

## Build for Google Play

1. Make a release key, once, and keep a safe backup: `keytool -genkey -v -keystore android/release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias kinline`
2. Create `android/key.properties`. Git ignores both files.

   ```
   storeFile=release.jks
   storePassword=...
   keyAlias=kinline
   keyPassword=...
   ```

3. Add the key's SHA-1 and SHA-256 fingerprints to the Firebase project, or Google sign-in will fail.
4. Raise `version` in `pubspec.yaml`, then run `flutter build appbundle`.

## Structure

```
lib/
  app/        Startup, Firebase setup, session, the three home tabs
  core/       Theme tokens, avatars, shared widgets, utilities
  features/
    intro/      Feature screens on first start
    auth/       Sign in, sign up, email confirmation, account deletion
    contacts/   Chats and People tabs, adding, blocking and reporting
    chat/       Conversation, composer, message actions
    notifications/  In-app banner, phone notifications, permission
    profile/    Settings, your profile and other people's
functions/    The server code that pushes new messages
tool/         Demo data for the emulators
```

Each feature has two layers:

- `data/` holds models and repositories. Only this layer talks to Firebase.
- `presentation/` holds screens, their controllers and their widgets.

Screens reach repositories through `context.session` and `context.auth`, so tests can pass in fakes. Colours, spacing, corner sizes and motion come only from `core/theme`.

## Image sources

- `assets/brand/logo.svg` is the original artwork. The Android launcher icons and launch screen are rendered from it. The iOS icons and launch images still show the previous colours.
- `assets/images/google.png` is Google's sign-in mark, carried over from the first version of this app.
- The avatars are drawn in code, in `lib/core/avatar/avatar_art.dart`. There are no image files behind them.
- Icons come from [Lucide](https://lucide.dev). The typeface is [Figtree](assets/fonts/OFL.txt).

## Check your changes

```sh
flutter analyze
flutter test
# With the emulators running
npm test --prefix functions
```
