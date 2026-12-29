import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/chat/data/message.dart';

/// State of one open conversation.
class ConversationController extends ChangeNotifier {
  ConversationController(this._chats, this.peerId) {
    _listen();
  }

  final ChatRepository _chats;
  final String peerId;
  StreamSubscription<List<Message>>? _subscription;
  final _markedRead = <String>{};
  final _arriving = <String>{};
  bool _isVisible = true;

  /// Newest first. Null until the first load.
  List<Message>? messages;
  bool hasError = false;
  Message? editing;
  int uploadsLeft = 0;

  String get myId => _chats.userId;

  void _listen() {
    _subscription = _chats
        .watchMessages(peerId)
        .listen(
          (latest) {
            final previous = messages;
            if (previous != null) {
              final known = {for (final message in previous) message.id};
              _arriving.addAll(
                latest.map((m) => m.id).where((id) => !known.contains(id)),
              );
            }
            messages = latest;
            _markRead();
            notifyListeners();
          },
          onError: (Object _) {
            hasError = true;
            notifyListeners();
          },
        );
  }

  void retry() {
    _subscription?.cancel();
    hasError = false;
    messages = null;
    notifyListeners();
    _listen();
  }

  /// True once for each message that arrived while the chat was open.
  bool takeArrival(String id) => _arriving.remove(id);

  /// Messages only count as read while the person can see them.
  set isVisible(bool value) {
    _isVisible = value;
    _markRead();
  }

  void _markRead() {
    if (!_isVisible) return;
    final unread = [
      for (final message in messages ?? const <Message>[])
        if (message.toId == myId &&
            message.readAt == null &&
            _markedRead.add(message.id))
          message,
    ];
    if (unread.isNotEmpty) _chats.markRead(peerId, unread).ignore();
  }

  void startEditing(Message message) {
    editing = message;
    notifyListeners();
  }

  void stopEditing() {
    editing = null;
    notifyListeners();
  }

  /// Sends new text, or saves the message being edited.
  // Completes when the server confirms, which may be much later when offline.
  Future<void> submit(String text) async {
    final original = editing;
    if (original == null) return _chats.sendText(peerId, text);
    stopEditing();
    if (text != original.body) await _chats.edit(peerId, original, text);
  }

  /// Returns the files that could not be sent.
  Future<List<File>> sendImages(List<File> files) async {
    final failed = <File>[];
    uploadsLeft += files.length;
    notifyListeners();
    for (final file in files) {
      try {
        await _chats.sendImage(peerId, file);
      } catch (_) {
        failed.add(file);
      }
      uploadsLeft--;
      notifyListeners();
    }
    return failed;
  }

  Future<void> delete(Message message) {
    if (editing?.id == message.id) stopEditing();
    return _chats.delete(peerId, message);
  }

  bool _isDisposed = false;

  @override
  void notifyListeners() {
    // An upload can finish after the person has left the chat.
    if (!_isDisposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
