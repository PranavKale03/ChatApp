import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/profile/data/profile_repository.dart';

/// The same id for both people, whichever of them asks.
String conversationId(String a, String b) =>
    a.compareTo(b) <= 0 ? '${a}_$b' : '${b}_$a';

class ChatRepository {
  ChatRepository(this._firestore, this._storage, this.userId);

  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final String userId;

  CollectionReference<Map<String, dynamic>> _messages(String peerId) =>
      _firestore
          .collection('chats')
          .doc(conversationId(userId, peerId))
          .collection('messages');

  /// Newest first.
  // ponytail: loads the whole conversation, page with limit() once chats
  // reach thousands of messages.
  Stream<List<Message>> watchMessages(String peerId) =>
      _messages(peerId)
          .orderBy('sent', descending: true)
          .snapshots(includeMetadataChanges: true)
          .map(_parse);

  Stream<Message?> watchLastMessage(String peerId) =>
      _messages(peerId)
          .orderBy('sent', descending: true)
          .limit(1)
          .snapshots()
          .map((snapshot) => _parse(snapshot).firstOrNull);

  Query<Map<String, dynamic>> _unread(String peerId) =>
      _messages(peerId)
          .where('toId', isEqualTo: userId)
          .where('read', isEqualTo: '');

  Stream<int> watchUnreadCount(String peerId) =>
      _unread(peerId).snapshots().map((snapshot) => snapshot.size);

  Future<void> sendText(String peerId, String text) =>
      _send(peerId, text, MessageType.text);

  Future<void> sendImage(String peerId, File file) async {
    final extension = file.path.split('.').last.toLowerCase();
    final name = '${DateTime.now().microsecondsSinceEpoch}.$extension';
    final ref = _storage.ref('images/${conversationId(userId, peerId)}/$name');
    await ref.putFile(
      file,
      SettableMetadata(contentType: imageContentType(extension)),
    );
    await _send(peerId, await ref.getDownloadURL(), MessageType.image);
  }

  Future<void> edit(String peerId, Message message, String text) =>
      _messages(peerId).doc(message.id).update({'msg': text});

  Future<void> delete(String peerId, Message message) async {
    await _messages(peerId).doc(message.id).delete();
    if (message.isImage) await _storage.refFromURL(message.body).delete();
  }

  /// Deletes every message and photo this person sent to [peerId].
  Future<void> eraseSent(String peerId) async {
    final sent = await _messages(peerId)
        .where('fromId', isEqualTo: userId)
        .get(const GetOptions(source: Source.server));
    // Photos first: once the messages are gone, nothing says where they are.
    for (final message in _parse(sent)) {
      if (message.isImage) {
        await ignoreMissing(_storage.refFromURL(message.body).delete());
      }
    }
    // A batch holds at most 500 changes.
    for (var start = 0; start < sent.docs.length; start += 400) {
      final batch = _firestore.batch();
      for (final doc in sent.docs.skip(start).take(400)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<void> markRead(String peerId, Iterable<Message> messages) {
    final batch = _firestore.batch();
    final now = millisFromDate(DateTime.now());
    for (final message in messages) {
      batch.update(_messages(peerId).doc(message.id), {'read': now});
    }
    return batch.commit();
  }

  /// For when the messages aren't loaded, as from a notification.
  Future<void> markAllRead(String peerId) async =>
      markRead(peerId, _parse(await _unread(peerId).get()));

  Future<void> _send(String peerId, String body, MessageType type) async {
    final now = DateTime.now();
    final batch = _firestore.batch()
      ..set(
        _messages(peerId).doc(millisFromDate(now)),
        Message(
          id: millisFromDate(now),
          fromId: userId,
          toId: peerId,
          body: body,
          sentAt: now,
          type: type,
        ).toJson(),
      )
      // Makes the chat appear for the other person, even on a first message.
      ..set(
        _firestore
            .collection('users')
            .doc(peerId)
            .collection('my_users')
            .doc(userId),
        const <String, dynamic>{},
      );
    await batch.commit();
  }

  static List<Message> _parse(QuerySnapshot<Map<String, dynamic>> snapshot) => [
    for (final doc in snapshot.docs)
      Message.fromJson(
        doc.id,
        doc.data(),
        isPending: doc.metadata.hasPendingWrites,
      ),
  ];
}
