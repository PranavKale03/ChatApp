// register(), the replacement for tokens, needs installation-id targeting
// enabled on a server first.
// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:developer';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/notifications/data/chat_alert.dart';
import 'package:kinline/features/notifications/data/chat_tray.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether this phone tells the signed-in person about new messages.
class NotificationRepository {
  NotificationRepository(
    this._firestore,
    this._messaging,
    this._userId, {
    required this.hasServer,
  });

  final FirebaseFirestore _firestore;
  final FirebaseMessaging _messaging;
  final String _userId;

  /// False with the local emulators, which can't reach a phone. The app then
  /// shows notifications itself for as long as Android keeps it running.
  final bool hasServer;

  static const _askedKey = 'asked_notifications';
  final _preferences = SharedPreferencesAsync();
  StreamSubscription<String>? _renewals;
  String? _token;

  /// The chat on screen, which needs no announcement.
  String? visibleChat;

  /// This phone's address for pushes. Kept apart from the profile, which
  /// other people can read.
  CollectionReference<Map<String, dynamic>> get _devices =>
      _firestore.collection('users').doc(_userId).collection('devices');

  Future<bool> isAllowed() async =>
      _isAllowed(await _messaging.getNotificationSettings());

  static bool _isAllowed(NotificationSettings settings) => const {
    AuthorizationStatus.authorized,
    AuthorizationStatus.provisional,
  }.contains(settings.authorizationStatus);

  /// True once per phone, and only while there is something to ask for.
  Future<bool> shouldOffer() async {
    if (await _preferences.getBool(_askedKey) ?? false) return false;
    if (await isAllowed()) return false;
    await _preferences.setBool(_askedKey, true);
    return true;
  }

  /// Android asks the person at most twice, then answers no by itself.
  Future<bool> askPhone() async {
    final isAllowed = _isAllowed(await _messaging.requestPermission());
    if (isAllowed) await connect();
    return isAllowed;
  }

  Future<void> openPhoneSettings() => ChatTray.instance.openPhoneSettings();

  /// Tells the server where to send this person's notifications.
  Future<void> connect() async {
    if (!hasServer || !await isAllowed()) return;
    _renewals ??= _messaging.onTokenRefresh.listen(_save);
    final token = await _messaging.getToken();
    if (token != null) await _save(token);
  }

  Future<void> _save(String token) async {
    final old = _token;
    _token = token;
    await _devices.doc(token).set({'updated': millisFromDate(DateTime.now())});
    if (old != null && old != token) await _devices.doc(old).delete();
  }

  /// Stops notifications on this phone, before signing out.
  Future<void> disconnect() async {
    await _renewals?.cancel();
    _renewals = null;
    // Must not keep the address below from being removed.
    await ChatTray.instance.forgetAll().catchError(
      (Object error) => log('Notifications stayed', error: error),
    );
    if (!hasServer) return;
    final token = _token;
    _token = null;
    if (token != null) await _devices.doc(token).delete();
    // The next person to sign in here gets an address of their own.
    await _messaging.deleteToken();
  }

  /// Forgets every phone this person used.
  Future<void> erase() async {
    await disconnect();
    final devices = await _devices.get(const GetOptions(source: Source.server));
    for (final doc in devices.docs) {
      await doc.reference.delete();
    }
  }

  Future<void> show(ChatAlert alert) => ChatTray.instance.show(alert);

  /// The person is reading [peer]'s chat.
  Future<void> seen(UserProfile peer) async {
    await ChatTray.instance.clear(peer.id);
    await ChatTray.instance.remember(AlertChat.of(peer, myId: _userId));
  }

  /// Tells the phone who this person talks to, the latest one last.
  Future<void> introduce(List<UserProfile> people) async {
    for (final person in people) {
      await ChatTray.instance.remember(AlertChat.of(person, myId: _userId));
    }
  }

  /// Leaves nothing about this person on the phone's own screens.
  Future<void> forget(String peerId) => ChatTray.instance.forget(peerId);
}
