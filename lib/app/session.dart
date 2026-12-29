import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:kinline/core/theme/theme_preference.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/chat/data/wallpaper_preference.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/notifications/data/notification_repository.dart';
import 'package:kinline/features/profile/data/profile_repository.dart';

/// What the app needs before anyone has signed in.
class AppServices {
  const AppServices({required this.auth, required this.openSession});

  final AuthRepository auth;
  final UserSession Function(User user) openSession;
}

/// Everything that belongs to one signed-in person.
class UserSession {
  UserSession({
    required this.userId,
    required this.email,
    required this.profile,
    required this.contacts,
    required this.chats,
    required this.notifications,
    this.displayName,
    this.photoUrl,
  });

  final String userId;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final ProfileRepository profile;
  final ContactRepository contacts;
  final ChatRepository chats;
  final NotificationRepository notifications;
  // Not late: it must be loaded before the first chat opens.
  final wallpaper = WallpaperPreference();

  Future<void> start() async {
    try {
      await profile.ensureExists(
        email: email,
        name: displayName,
        imageUrl: photoUrl,
      );
      await profile.setOnline(true);
      await notifications.connect();
    } catch (error, stack) {
      // Chatting still works without presence, so carry on.
      log('Session start was incomplete', error: error, stackTrace: stack);
    }
  }

  /// Removes everything this person stored. Safe to run again if interrupted.
  Future<void> erase() async {
    // Writes wait forever when offline, so give up instead.
    Future<void> step(Future<void> work) =>
        work.timeout(const Duration(seconds: 60));

    for (final id in await contacts.everyone()) {
      await step(chats.eraseSent(id));
      await step(contacts.forget(id));
    }
    await step(contacts.eraseBlocked());
    await step(notifications.erase());
    await step(profile.erase());
  }

  /// Goes offline and stops this phone's notifications, before signing out.
  Future<void> end() async {
    try {
      await Future.wait([
        profile.setOnline(false),
        notifications.disconnect(),
        // A slow connection mustn't hold the person here.
      ]).timeout(const Duration(seconds: 3));
    } catch (error, stack) {
      log('Session end was incomplete', error: error, stackTrace: stack);
    }
  }
}

/// Gives every screen the services, and the session once there is one.
class SessionScope extends InheritedWidget {
  const SessionScope({
    super.key,
    required this.auth,
    required this.theme,
    required this.session,
    required super.child,
  });

  final AuthRepository auth;
  final ThemePreference theme;
  final UserSession? session;

  static SessionScope _of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SessionScope>()!;

  @override
  bool updateShouldNotify(SessionScope oldWidget) => false;
}

extension SessionContext on BuildContext {
  AuthRepository get auth => SessionScope._of(this).auth;

  ThemePreference get themePreference => SessionScope._of(this).theme;

  /// Only for screens behind sign-in.
  UserSession get session => SessionScope._of(this).session!;
}
