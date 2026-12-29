import 'dart:developer';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:kinline/app/background.dart';
import 'package:kinline/app/session.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/notifications/data/chat_tray.dart';
import 'package:kinline/features/notifications/data/notification_repository.dart';
import 'package:kinline/features/profile/data/profile_repository.dart';
import 'package:kinline/firebase_options.dart';

/// Run with `--dart-define=USE_EMULATORS=true` to develop against the local
/// Firebase emulators. See the README.
const _useEmulators = bool.fromEnvironment('USE_EMULATORS') && !kReleaseMode;

/// This computer's address on the Wi-Fi, for trying a demo build on a phone.
const _emulatorHost = String.fromEnvironment('EMULATOR_HOST');

/// Also used without the app's screens, to handle notifications.
Future<void> connectFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (_useEmulators) {
    // The Android emulator reaches this computer at 10.0.2.2.
    final host = _emulatorHost.isNotEmpty
        ? _emulatorHost
        : Platform.isAndroid
        ? '10.0.2.2'
        : 'localhost';
    await FirebaseAuth.instance.useAuthEmulator(host, 9099);
    FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
    await FirebaseStorage.instance.useStorageEmulator(host, 9199);
  }
}

Future<AppServices> setUpFirebase() async {
  await connectFirebase();
  final firestore = FirebaseFirestore.instance;
  final storage = FirebaseStorage.instance;
  final messaging = FirebaseMessaging.instance;

  try {
    FirebaseMessaging.onBackgroundMessage(onBackgroundPush);
    await ChatTray.instance.start(onNotificationAction);
    await ChatTray.instance.readLaunch();
  } catch (error, stack) {
    // Chatting works without notifications, so still open the app.
    log('Notifications are off', error: error, stackTrace: stack);
  }

  return AppServices(
    auth: AuthRepository(
      FirebaseAuth.instance,
      googleClientId: Platform.isIOS
          ? DefaultFirebaseOptions.currentPlatform.iosClientId
          : null,
    ),
    openSession: (user) => UserSession(
      userId: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
      profile: ProfileRepository(firestore, storage, user.uid),
      notifications: NotificationRepository(
        firestore,
        messaging,
        user.uid,
        hasServer: !_useEmulators,
      ),
      contacts: ContactRepository(firestore, user.uid),
      chats: ChatRepository(firestore, storage, user.uid),
    ),
  );
}
