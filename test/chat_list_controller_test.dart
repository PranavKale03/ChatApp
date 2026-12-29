import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';

void main() {
  test('chats sort by latest message, people by name, both filter', () async {
    final contacts = _Contacts({'a': 'Asha', 'b': 'Baba', 'c': 'Charu'});
    final controller = ChatListController(
      contacts,
      _Chats({'a': DateTime(2026), 'b': DateTime(2026, 2)}),
    );
    expect(controller.isLoading, isTrue);

    await pumpEventQueue();
    expect(controller.isLoading, isFalse);
    List<String> names(List<ChatThread> threads) => [
      for (final thread in threads) thread.peer.name,
    ];
    expect(names(controller.chatsMatching('')), ['Baba', 'Asha']);
    expect(names(controller.peopleMatching('')), ['Asha', 'Baba', 'Charu']);
    expect(names(controller.chatsMatching(' ASH ')), ['Asha']);
    expect(names(controller.peopleMatching('c@example')), ['Charu']);

    contacts.ids.add({'c'});
    await pumpEventQueue();
    expect(controller.chatsMatching(''), isEmpty);
    expect(names(controller.peopleMatching('')), ['Charu']);
    controller.dispose();
  });

  test('blocked people leave the list and its count until unblocked', () async {
    final contacts = _Contacts({'a': 'Asha', 'b': 'Baba'});
    final controller = ChatListController(
      contacts,
      _Chats({'a': DateTime(2026), 'b': DateTime(2026, 2)}, unread: 2),
    );
    await pumpEventQueue();
    expect(controller.unreadChats, 2);

    contacts.blocked.add({'b'});
    await pumpEventQueue();
    expect(controller.chatsMatching('').single.peer.name, 'Asha');
    expect(controller.peopleMatching('').single.peer.name, 'Asha');
    expect(controller.unreadChats, 1);

    contacts.blocked.add({});
    await pumpEventQueue();
    expect(controller.chatsMatching(''), hasLength(2));
    controller.dispose();
  });

  test('only new, recent, unread messages from others are announced', () async {
    final contacts = _Contacts({'a': 'Asha', 'b': 'Baba'});
    contacts.ids.add({'a'});
    final chats = _LiveChats();
    final announced = <String>[];
    final controller = ChatListController(
      contacts,
      chats,
      onArrival: (peer, message) => announced.add('${peer.id} ${message.body}'),
    );
    final now = DateTime.now();
    Future<void> arrive(
      String peerId,
      String body, {
      Duration age = Duration.zero,
      String? from,
      DateTime? readAt,
    }) {
      chats
          .last(peerId)
          .add(
            Message(
              id: body,
              fromId: from ?? peerId,
              toId: 'me',
              body: body,
              sentAt: now.subtract(age),
              readAt: readAt,
            ),
          );
      return pumpEventQueue();
    }

    await pumpEventQueue();
    await arrive('a', 'waiting', age: const Duration(seconds: 50));
    expect(announced, isEmpty);
    await arrive('a', 'new', age: const Duration(seconds: 40));
    await arrive('a', 'mine', age: const Duration(seconds: 30), from: 'me');
    await arrive('a', 'read', age: const Duration(seconds: 20), readAt: now);
    // Deleting the newest message brings back an older one.
    await arrive('a', 'new', age: const Duration(seconds: 40));
    expect(announced, ['a new']);

    // The first message from someone new.
    contacts.ids.add({'a', 'b'});
    await pumpEventQueue();
    await arrive('b', 'hello', age: const Duration(seconds: 10));
    expect(announced, ['a new', 'b hello']);
    controller.dispose();
  });
}

class _LiveChats extends Fake implements ChatRepository {
  final _last = <String, StreamController<Message?>>{};

  StreamController<Message?> last(String id) =>
      _last.putIfAbsent(id, StreamController.broadcast);

  @override
  Stream<Message?> watchLastMessage(String peerId) => last(peerId).stream;

  @override
  Stream<int> watchUnreadCount(String peerId) => Stream.value(0);
}

class _Contacts extends Fake implements ContactRepository {
  _Contacts(this.names) {
    ids.add(names.keys.toSet());
    blocked.add({});
  }

  final Map<String, String> names;
  final ids = StreamController<Set<String>>();
  final blocked = StreamController<Set<String>>();

  @override
  Stream<Set<String>> watchContactIds() => ids.stream;

  @override
  Stream<Set<String>> watchBlockedIds() => blocked.stream;

  @override
  Stream<UserProfile?> watchProfile(String id) => Stream.value(
    UserProfile(id: id, name: names[id]!, email: '$id@example.com'),
  );
}

class _Chats extends Fake implements ChatRepository {
  _Chats(this.lastSent, {this.unread = 0});

  final Map<String, DateTime> lastSent;
  final int unread;

  @override
  Stream<int> watchUnreadCount(String peerId) => Stream.value(unread);

  @override
  Stream<Message?> watchLastMessage(String peerId) {
    final sentAt = lastSent[peerId];
    return Stream.value(
      sentAt == null
          ? null
          : Message(
              id: '1',
              fromId: peerId,
              toId: 'me',
              body: '',
              sentAt: sentAt,
            ),
    );
  }
}
