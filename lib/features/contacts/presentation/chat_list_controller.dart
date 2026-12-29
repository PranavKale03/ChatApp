import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';

/// One row of the chat list.
class ChatThread {
  const ChatThread({required this.peer, this.lastMessage, this.unread = 0});

  final UserProfile peer;
  final Message? lastMessage;
  final int unread;
}

/// Joins contacts, last messages and unread counts into one sorted list.
// ponytail: three listeners per contact. Past a few hundred contacts, store a
// summary document per chat and listen to that one query instead.
class ChatListController extends ChangeNotifier {
  ChatListController(this._contacts, this._chats, {this.onArrival}) {
    _idsSubscription = _contacts.watchContactIds().listen(
      (ids) => _syncContacts(ids: ids),
      onError: _fail,
    );
    _blockedSubscription = _contacts.watchBlockedIds().listen(
      (blocked) => _syncContacts(blocked: blocked),
      onError: _fail,
    );
  }

  final ContactRepository _contacts;
  final ChatRepository _chats;

  /// Told about each new message from someone else, as it comes in.
  final void Function(UserProfile peer, Message message)? onArrival;
  late final StreamSubscription<Set<String>> _idsSubscription;
  late final StreamSubscription<Set<String>> _blockedSubscription;
  final _entries = <String, _Entry>{};
  Set<String>? _ids;
  Set<String>? _blocked;
  bool _hasSynced = false;
  bool _hasError = false;

  bool get hasError => _hasError;
  bool get isLoading =>
      !_hasError &&
      (_ids == null ||
          _blocked == null ||
          _entries.values.any((e) => !e.isReady));
  bool get hasContacts => _entries.isNotEmpty;

  /// How many chats are waiting, not how many messages.
  int get unreadChats => _entries.values.where((e) => e.unread > 0).length;

  /// Conversations with [query] in the name or email, most recent first.
  List<ChatThread> chatsMatching(String query) => [
    for (final thread in _matching(query))
      if (thread.lastMessage != null) thread,
  ]..sort((a, b) => b.lastMessage!.sentAt.compareTo(a.lastMessage!.sentAt));

  /// Everyone with [query] in the name or email, by name.
  List<ChatThread> peopleMatching(String query) => _matching(query).toList()
    ..sort(
      (a, b) => a.peer.name.toLowerCase().compareTo(b.peer.name.toLowerCase()),
    );

  Iterable<ChatThread> _matching(String query) sync* {
    final needle = query.trim().toLowerCase();
    for (final entry in _entries.values) {
      final peer = entry.peer;
      if (peer == null) continue;
      if (peer.name.toLowerCase().contains(needle) ||
          peer.email.toLowerCase().contains(needle)) {
        yield ChatThread(
          peer: peer,
          lastMessage: entry.last,
          unread: entry.unread,
        );
      }
    }
  }

  void _syncContacts({Set<String>? ids, Set<String>? blocked}) {
    _ids = ids ?? _ids;
    _blocked = blocked ?? _blocked;
    final isFirstLoad = _entries.isEmpty && !_hasSynced;
    if (_ids == null || _blocked == null) return;
    ids = _ids!.difference(_blocked!);
    _hasSynced = true;
    _entries.removeWhere((id, entry) {
      if (ids!.contains(id)) return false;
      entry.cancel();
      return true;
    });
    for (final id in ids.difference(_entries.keys.toSet())) {
      final entry = _entries[id] = _Entry();
      // Someone who joins the list later does so by writing.
      if (!isFirstLoad) entry.lastSeen = DateTime(0);
      entry.subscriptions
        ..add(
          _contacts.watchProfile(id).listen((peer) {
            entry
              ..peer = peer
              ..hasPeer = true;
            _announce(entry);
            notifyListeners();
          }, onError: _fail),
        )
        ..add(
          _chats.watchLastMessage(id).listen((message) {
            entry
              ..last = message
              ..hasLast = true;
            _announce(entry);
            notifyListeners();
          }, onError: _fail),
        )
        ..add(
          _chats.watchUnreadCount(id).listen((count) {
            entry.unread = count;
            notifyListeners();
          }, onError: _fail),
        );
    }
    notifyListeners();
  }

  void _announce(_Entry entry) {
    final _Entry(:peer, :last, :lastSeen) = entry;
    if (peer == null || !entry.hasLast) return;
    final sentAt = last?.sentAt ?? DateTime(0);
    if (lastSeen == null || sentAt.isAfter(lastSeen)) entry.lastSeen = sentAt;
    if (last == null || lastSeen == null || !sentAt.isAfter(lastSeen)) return;
    // Older ones were waiting while the app was away, and the list shows them.
    // ponytail: trusts the sender's clock, use server times if that misfires.
    final isRecent = DateTime.now().difference(sentAt).inMinutes < 1;
    if (last.fromId == peer.id && last.readAt == null && isRecent) {
      onArrival?.call(peer, last);
    }
  }

  void _fail(Object error) {
    _hasError = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _idsSubscription.cancel();
    _blockedSubscription.cancel();
    for (final entry in _entries.values) {
      entry.cancel();
    }
    super.dispose();
  }
}

class _Entry {
  UserProfile? peer;
  Message? last;
  int unread = 0;

  /// When the newest message known so far was sent. Null until the first load.
  DateTime? lastSeen;
  bool hasPeer = false;
  bool hasLast = false;
  final subscriptions = <StreamSubscription<void>>[];

  bool get isReady => hasPeer && hasLast;

  void cancel() {
    for (final subscription in subscriptions) {
      subscription.cancel();
    }
  }
}
