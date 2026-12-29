import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_controller.dart';

void main() {
  late _Chats chats;
  late ConversationController controller;

  setUp(() {
    chats = _Chats();
    controller = ConversationController(chats, 'peer');
  });
  tearDown(() => controller.dispose());

  Message incoming(String id) => Message(
    id: id,
    fromId: 'peer',
    toId: 'me',
    body: id,
    sentAt: DateTime(2026),
  );

  test('marks messages read once, and only while visible', () async {
    chats.stream.add([incoming('1')]);
    await pumpEventQueue();
    chats.stream.add([incoming('1')]);
    await pumpEventQueue();
    expect(chats.read, ['1']);

    controller.isVisible = false;
    chats.stream.add([incoming('2'), incoming('1')]);
    await pumpEventQueue();
    expect(chats.read, ['1']);

    controller.isVisible = true;
    expect(chats.read, ['1', '2']);
  });

  test('only messages after the first load count as arriving', () async {
    chats.stream.add([incoming('1')]);
    await pumpEventQueue();
    chats.stream.add([incoming('2'), incoming('1')]);
    await pumpEventQueue();
    expect(controller.takeArrival('1'), isFalse);
    expect(controller.takeArrival('2'), isTrue);
    expect(controller.takeArrival('2'), isFalse);
  });

  test('submit edits when editing, otherwise sends', () async {
    await controller.submit('hello');
    controller.startEditing(incoming('9'));
    await controller.submit('changed');
    expect(chats.log, ['send hello', 'edit 9 changed']);
    expect(controller.editing, isNull);
  });
}

class _Chats extends Fake implements ChatRepository {
  final stream = StreamController<List<Message>>();
  final read = <String>[];
  final log = <String>[];

  @override
  String get userId => 'me';

  @override
  Stream<List<Message>> watchMessages(String peerId) => stream.stream;

  @override
  Future<void> markRead(String peerId, Iterable<Message> messages) async =>
      read.addAll(messages.map((m) => m.id));

  @override
  Future<void> sendText(String peerId, String text) async =>
      log.add('send $text');

  @override
  Future<void> edit(String peerId, Message message, String text) async =>
      log.add('edit ${message.id} $text');
}
