import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:kinline/app/firebase_setup.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/notifications/data/chat_alert.dart';
import 'package:kinline/features/notifications/data/chat_tray.dart';

// Android runs these without the app's screens, even when the app is closed.

/// A message came in while the app wasn't on screen.
@pragma('vm:entry-point')
Future<void> onBackgroundPush(RemoteMessage push) async {
  final alert = ChatAlert.tryParse(push.data);
  if (alert == null) return;
  await connectFirebase();
  // It may have been on its way when someone else signed in on this phone.
  if (FirebaseAuth.instance.currentUser?.uid != alert.chat.myId) return;
  await ChatTray.instance.start(onNotificationAction);
  await ChatTray.instance.show(alert);
}

/// Reply or Mark as read was used on a notification.
@pragma('vm:entry-point')
Future<void> onNotificationAction(NotificationResponse response) async {
  final chat = AlertChat.tryParse(response.payload);
  if (chat == null) return;
  WidgetsFlutterBinding.ensureInitialized();
  await connectFirebase();
  final tray = ChatTray.instance;
  await tray.start(onNotificationAction);
  final reply = response.actionId == ChatTray.replyAction
      ? response.input?.trim() ?? ''
      : '';
  var isSent = FirebaseAuth.instance.currentUser?.uid == chat.myId;
  if (isSent) {
    final chats = ChatRepository(
      FirebaseFirestore.instance,
      FirebaseStorage.instance,
      chat.myId,
    );
    try {
      // Offline, both are saved on the phone and sent later, so don't wait.
      await Future.wait([
        if (reply.isNotEmpty) chats.sendText(chat.peerId, reply),
        chats.markAllRead(chat.peerId),
      ]).timeout(const Duration(seconds: 8), onTimeout: () => const []);
    } catch (error, stack) {
      log('Notification action failed', error: error, stackTrace: stack);
      isSent = false;
    }
  }
  if (reply.isNotEmpty) await tray.showReply(chat, reply, isSent: isSent);
}
