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
}

class _Contacts extends Fake implements ContactRepository {
  _Contacts(this.names) {
    ids.add(names.keys.toSet());
  }

  final Map<String, String> names;
  final ids = StreamController<Set<String>>();

  @override
  Stream<Set<String>> watchContactIds() => ids.stream;

  @override
  Stream<UserProfile?> watchProfile(String id) => Stream.value(
    UserProfile(id: id, name: names[id]!, email: '$id@example.com'),
  );
}

class _Chats extends Fake implements ChatRepository {
  _Chats(this.lastSent);

  final Map<String, DateTime> lastSent;

  @override
  Stream<int> watchUnreadCount(String peerId) => Stream.value(0);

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
