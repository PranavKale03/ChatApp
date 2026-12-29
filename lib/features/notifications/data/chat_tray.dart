import 'dart:async';
import 'dart:developer';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:kinline/core/avatar/avatar_art.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/features/notifications/data/chat_alert.dart';

/// The phone's own notifications: one per chat, holding its new messages.
class ChatTray {
  ChatTray._();

  static final instance = ChatTray._();

  static const replyAction = 'reply';
  static const readAction = 'read';

  static const _me = Person(key: 'me', name: 'You');

  /// Handled by `People.kt`, only while the app's screens are running.
  static const _people = MethodChannel('kinline/people');

  /// Android keeps one tap target per number, so every chat needs its own, the
  /// same each time. Kept small because the library multiplies it by 16.
  @visibleForTesting
  static int idFor(String peerId) =>
      peerId.codeUnits.fold(7, (sum, unit) => (sum * 31 + unit) & 0x7ffffff);

  final _plugin = FlutterLocalNotificationsPlugin();

  /// The chat to open because its notification was tapped. Whoever opens it
  /// sets this back to null.
  final tapped = ValueNotifier<AlertChat?>(null);

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation();

  Future<void> start(
    DidReceiveBackgroundNotificationResponseCallback onAction,
  ) => _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: _open,
    onDidReceiveBackgroundNotificationResponse: onAction,
  );

  /// Notices when a notification is what started the app.
  Future<void> readLaunch() async {
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _open(launch!.notificationResponse);
    }
  }

  void _open(NotificationResponse? response) =>
      tapped.value = AlertChat.tryParse(response?.payload);

  Future<void> show(ChatAlert alert) =>
      _post(alert.chat, alert.text, alert.sentAt);

  /// Adds the person's own reply, quietly. The phone waits for this change
  /// before it stops showing the reply as being sent.
  Future<void> showReply(AlertChat chat, String text, {required bool isSent}) =>
      _post(
        chat,
        text,
        // Android keeps whole milliseconds.
        DateTime.fromMillisecondsSinceEpoch(
          DateTime.now().millisecondsSinceEpoch,
        ),
        isMine: true,
        isSent: isSent,
      );

  Future<void> clear(String peerId) =>
      _plugin.cancel(id: idFor(peerId), tag: peerId);

  /// Lets the phone treat this chat as a conversation, with a large picture.
  Future<void> remember(AlertChat chat) async {
    final picture = await _picture(chat);
    if (picture == null || defaultTargetPlatform != TargetPlatform.android) {
      return;
    }
    await _people.invokeMethod<void>('remember', {
      'id': chat.peerId,
      'name': chat.name,
      'picture': picture,
      'payload': chat.payload,
    });
  }

  Future<void> forget(String peerId) async {
    await clear(peerId);
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _people.invokeMethod<void>('forget', peerId);
    }
  }

  Future<void> forgetAll() async {
    await _plugin.cancelAll();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await _people.invokeMethod<void>('forgetAll');
    }
  }

  Future<void> openPhoneSettings() => _plugin.openAppNotificationSettings();

  Future<void> _last = Future.value();

  /// One at a time. Each adds to what is already shown, so two at once, as when
  /// several arrive while the app wakes up, would lose one.
  Future<void> _post(
    AlertChat chat,
    String text,
    DateTime at, {
    bool isMine = false,
    bool isSent = true,
  }) {
    final post = _last.then(
      (_) => _add(chat, text, at, isMine: isMine, isSent: isSent),
    );
    _last = post.catchError((_) {});
    return post;
  }

  Future<List<Message>> _shown(AlertChat chat) async =>
      (await _android?.getActiveNotificationMessagingStyle(
        id: idFor(chat.peerId),
        tag: chat.peerId,
      ))?.messages ??
      const [];

  Future<void> _add(
    AlertChat chat,
    String text,
    DateTime at, {
    bool isMine = false,
    bool isSent = true,
  }) async {
    bool isThis(Message m) => m.text == text && m.timestamp == at;
    final earlier = await _shown(chat);
    // A push can be delivered twice.
    if (earlier.any(isThis)) return;

    final picture = await _picture(chat);
    final icon = picture == null ? null : ByteArrayAndroidIcon(picture);
    final peer = Person(key: chat.peerId, name: chat.name, icon: icon);
    final messages = [
      // Pictures aren't handed back, so everyone is filled in again.
      for (final m in earlier)
        Message(
          m.text,
          m.timestamp,
          m.person?.key == chat.peerId ? peer : null,
        ),
      Message(text, at, isMine ? null : peer),
    ]..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    await _plugin.show(
      id: idFor(chat.peerId),
      title: chat.name,
      body: text,
      payload: chat.payload,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'chats',
          'Messages',
          tag: chat.peerId,
          shortcutId: chat.peerId,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.message,
          color: ChatColors.light.band,
          largeIcon: picture == null ? null : ByteArrayAndroidBitmap(picture),
          subText: isSent ? null : 'Reply not sent',
          silent: isMine,
          when: at.millisecondsSinceEpoch,
          styleInformation: MessagingStyleInformation(_me, messages: messages),
          actions: [
            AndroidNotificationAction(
              replyAction,
              'Reply',
              inputs: [
                AndroidNotificationActionInput(label: 'Message ${chat.name}'),
              ],
              allowGeneratedReplies: true,
              cancelNotification: false,
              semanticAction: SemanticAction.reply,
            ),
            const AndroidNotificationAction(
              readAction,
              'Mark as read',
              semanticAction: SemanticAction.markAsRead,
            ),
          ],
        ),
      ),
    );
    // Android takes a moment to list it, and the next one must see it.
    for (var i = 0; i < 20 && !(await _shown(chat)).any(isThis); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  /// The same round picture the app shows. A notification without one still
  /// says who wrote, so never hold it up for long.
  static Future<Uint8List?> _picture(AlertChat chat) async {
    final chosen = AvatarDesign.tryParse(chat.image);
    if (chosen == null && chat.image.isNotEmpty) {
      try {
        return await _photo(chat.image).timeout(const Duration(seconds: 5));
      } catch (error) {
        log('No photo for the notification', error: error);
      }
    }
    try {
      return await _draw(
        (canvas, size) => paintAvatar(
          canvas,
          size,
          chosen ?? AvatarDesign.forId(chat.peerId),
        ),
      ).timeout(const Duration(seconds: 3));
    } catch (error) {
      log('No avatar for the notification', error: error);
      return null;
    }
  }

  static Future<Uint8List> _photo(String url) async {
    final file = await DefaultCacheManager().getSingleFile(url);
    final codec = await ui.instantiateImageCodec(
      await file.readAsBytes(),
      targetWidth: _pictureSize,
    );
    final image = (await codec.getNextFrame()).image;
    return _draw((canvas, size) {
      final side = image.width < image.height ? image.width : image.height;
      canvas
        ..clipPath(ui.Path()..addOval(ui.Offset.zero & size))
        ..drawImageRect(
          image,
          ui.Rect.fromCenter(
            center: ui.Offset(image.width / 2, image.height / 2),
            width: side.toDouble(),
            height: side.toDouble(),
          ),
          ui.Offset.zero & size,
          ui.Paint()..filterQuality = ui.FilterQuality.medium,
        );
    });
  }

  static const _pictureSize = 192;

  static Future<Uint8List> _draw(
    void Function(ui.Canvas canvas, ui.Size size) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(ui.Canvas(recorder), ui.Size.square(_pictureSize.toDouble()));
    final image = await recorder.endRecording().toImage(
      _pictureSize,
      _pictureSize,
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }
}
