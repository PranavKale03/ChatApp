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
  ChatListController(this._contacts, this._chats) {
    _idsSubscription = _contacts.watchContactIds().listen(
      _syncContacts,
      onError: _fail,
    );
  }

  final ContactRepository _contacts;
  final ChatRepository _chats;
  late final StreamSubscription<Set<String>> _idsSubscription;
  final _entries = <String, _Entry>{};
  bool _hasIds = false;
  bool _hasError = false;

  bool get hasError => _hasError;
  bool get isLoading =>
      !_hasError && (!_hasIds || _entries.values.any((e) => !e.isReady));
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

  void _syncContacts(Set<String> ids) {
    _hasIds = true;
    _entries.removeWhere((id, entry) {
      if (ids.contains(id)) return false;
      entry.cancel();
      return true;
    });
    for (final id in ids.difference(_entries.keys.toSet())) {
      final entry = _entries[id] = _Entry();
      entry.subscriptions
        ..add(
          _contacts.watchProfile(id).listen((peer) {
            entry
              ..peer = peer
              ..hasPeer = true;
            notifyListeners();
          }, onError: _fail),
        )
        ..add(
          _chats.watchLastMessage(id).listen((message) {
            entry
              ..last = message
              ..hasLast = true;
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

  void _fail(Object error) {
    _hasError = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _idsSubscription.cancel();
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
