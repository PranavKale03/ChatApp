import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/theme/theme_preference.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_screen.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/notifications/data/notification_repository.dart';
import 'package:kinline/features/profile/data/profile_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  const peer = UserProfile(id: 'peer', name: 'Dev', email: 'dev@example.com');

  Message message(int i, {String from = 'peer'}) => Message(
    id: '$i',
    fromId: from,
    toId: from == 'me' ? 'peer' : 'me',
    body: 'Message $i',
    sentAt: DateTime(2026).add(Duration(hours: i)),
  );

  testWidgets(
    'messages clear the keyboard, and sending returns to the newest',
    (tester) async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      tester.view
        ..physicalSize = const Size(400, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final chats = _Chats();
      final history = [for (var i = 40; i > 0; i--) message(i)];
      await tester.pumpWidget(
        SessionScope(
          auth: _Auth(),
          theme: ThemePreference(),
          session: UserSession(
            userId: 'me',
            email: 'me@example.com',
            profile: _Profile(),
            contacts: _Contacts(),
            chats: chats,
            notifications: _Notifications(),
          ),
          child: MaterialApp(
            theme: AppTheme.light,
            home: const ConversationScreen(peer: peer),
          ),
        ),
      );
      chats.stream.add(history);
      await tester.pumpAndSettle();

      final field = find.byType(TextField);
      double lastMessageBottom() =>
          tester.getBottomLeft(find.text('Message 40')).dy;
      expect(lastMessageBottom(), lessThan(tester.getTopLeft(field).dy));

      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(field).dy, lessThan(500));
      expect(lastMessageBottom(), lessThan(tester.getTopLeft(field).dy));
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();

      final jump = find.byTooltip('Go to newest message').hitTestable();
      expect(jump, findsNothing);
      await tester.drag(find.byType(ListView), const Offset(0, 600));
      await tester.pumpAndSettle();
      await tester.tap(jump);
      await tester.pumpAndSettle();
      expect(jump, findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, 900));
      await tester.pumpAndSettle();
      chats.stream.add([message(41, from: 'me'), ...history]);
      await tester.pumpAndSettle();
      expect(find.text('Message 41').hitTestable(), findsOneWidget);
    },
  );
}

class _Chats extends Fake implements ChatRepository {
  final stream = StreamController<List<Message>>();

  @override
  String get userId => 'me';

  @override
  Stream<List<Message>> watchMessages(String peerId) => stream.stream;

  @override
  Future<void> markRead(String peerId, Iterable<Message> messages) async {}
}

class _Contacts extends Fake implements ContactRepository {
  @override
  Stream<UserProfile?> watchProfile(String id) => const Stream.empty();
}

class _Profile extends Fake implements ProfileRepository {}

class _Notifications extends Fake implements NotificationRepository {
  @override
  String? visibleChat;

  @override
  Future<void> seen(UserProfile peer) async {}
}

class _Auth extends Fake implements AuthRepository {}
