import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/theme/theme_preference.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/notifications/data/chat_alert.dart';
import 'package:kinline/features/notifications/data/chat_tray.dart';
import 'package:kinline/features/notifications/data/notification_repository.dart';
import 'package:kinline/features/notifications/presentation/message_banner.dart';
import 'package:kinline/features/notifications/presentation/notification_choice.dart';
import 'package:kinline/features/profile/data/profile_repository.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty(),
  );

  const peer = UserProfile(
    id: 'a',
    name: 'Asha Rao',
    email: 'asha@example.com',
    imageUrl: 'avatar:3:1',
  );

  test('a push survives the trip to a notification, and junk is ignored', () {
    final push = {
      'fromId': 'a',
      'toId': 'me',
      'type': 'text',
      'sent': '1700000000000',
      'text': 'Dinner?',
      'name': 'Asha',
      'image': 'avatar:3:1',
    };
    final alert = ChatAlert.tryParse(push)!;
    expect(alert.text, 'Dinner?');
    expect(alert.sentAt.millisecondsSinceEpoch, 1700000000000);
    final chat = AlertChat.tryParse(alert.chat.payload)!;
    expect(
      (chat.myId, chat.peerId, chat.name, chat.image),
      ('me', 'a', 'Asha', 'avatar:3:1'),
    );
    expect(
      ChatAlert.tryParse({...push, 'type': 'image', 'text': ''})!.text,
      'Sent a photo',
    );
    for (final missing in ['fromId', 'toId', 'sent']) {
      expect(ChatAlert.tryParse({...push}..remove(missing)), isNull);
    }
    for (final junk in [null, '', '[]', '{}', '{"toId":3,"fromId":"a"}']) {
      expect(AlertChat.tryParse(junk), isNull);
    }
  });

  test('every chat has its own notification number', () {
    final ids = {for (var i = 0; i < 5000; i++) ChatTray.idFor('person$i')};
    expect(ids, hasLength(5000));
    expect(ids.every((id) => id >= 0 && id * 16 < 0x7fffffff), isTrue);
    expect(ChatTray.idFor('a'), 7 * 31 + 97);
  });

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    NotificationRepository? notifications,
    double textScale = 1,
    ThemeData? theme,
  }) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SessionScope(
        auth: _Auth(),
        theme: ThemePreference(),
        session: UserSession(
          userId: 'me',
          email: 'me@example.com',
          profile: _Profile(),
          contacts: _Contacts(),
          chats: _Chats(),
          notifications: notifications ?? _Notifications(),
        ),
        child: MaterialApp(
          theme: theme ?? AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: home,
        ),
      ),
    );
  }

  testWidgets('the banner opens, leaves by itself, or is pushed away', (
    tester,
  ) async {
    for (final (action, opens) in [('tap', 1), ('wait', 0), ('push', 0)]) {
      var opened = 0;
      var gone = 0;
      await show(
        tester,
        MessageBanner(
          key: ValueKey(action),
          person: peer,
          text: 'Dinner at 8? ' * 20,
          onOpen: () => opened++,
          onGone: () => gone++,
        ),
        theme: action == 'wait' ? AppTheme.dark : null,
        textScale: action == 'push' ? 2 : 1,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(gone, 0);
      expect(find.text('Asha Rao').hitTestable(), findsOneWidget);
      final card = find.descendant(
        of: find.byType(MessageBanner),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(card).height, lessThan(200));
      if (action == 'tap') await tester.tap(find.text('Asha Rao'));
      if (action == 'push') {
        await tester.fling(find.text('Asha Rao'), const Offset(0, -200), 1200);
      }
      if (action == 'wait') await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect((opened, gone), (opens, 1), reason: action);
    }
  });

  testWidgets('the phone asks only after a yes, and only once', (tester) async {
    for (final (answer, asked) in [('Not now', 0), ('Turn on', 1)]) {
      final notifications = _Notifications();
      await show(
        tester,
        Builder(
          key: ValueKey(answer),
          builder: (context) => TextButton(
            onPressed: () => offerNotifications(context, peer),
            child: const Text('Send'),
          ),
        ),
        notifications: notifications,
        textScale: answer == 'Not now' ? 2 : 1,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(find.text('Know when Asha replies?'), findsOneWidget);
      expect(notifications.asked, 0);
      await tester.ensureVisible(find.text(answer));
      await tester.tap(find.text(answer));
      await tester.pumpAndSettle();
      expect(notifications.asked, asked);

      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(find.text('Know when Asha replies?'), findsNothing);
    }
  });

  testWidgets('the settings row asks, then leads to the phone', (tester) async {
    final notifications = _Notifications();
    await show(
      tester,
      const Material(child: NotificationRow()),
      notifications: notifications,
    );
    await tester.pumpAndSettle();
    expect(find.text('Off'), findsOneWidget);
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect((notifications.asked, notifications.settings), (1, 1));

    notifications.phoneSays = true;
    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect(find.text('On'), findsOneWidget);
    expect((notifications.asked, notifications.settings), (2, 1));

    await tester.tap(find.text('Notifications'));
    await tester.pumpAndSettle();
    expect((notifications.asked, notifications.settings), (2, 2));
  });
}

class _Notifications extends Fake implements NotificationRepository {
  bool phoneSays = false;
  bool isOn = false;
  int asked = 0;
  int settings = 0;
  bool _offered = false;

  @override
  Future<bool> isAllowed() async => isOn;

  @override
  Future<bool> shouldOffer() async {
    final isFirst = !_offered;
    _offered = true;
    return isFirst;
  }

  @override
  Future<bool> askPhone() async {
    asked++;
    return isOn = phoneSays;
  }

  @override
  Future<void> connect() async {}

  @override
  Future<void> openPhoneSettings() async => settings++;
}

class _Auth extends Fake implements AuthRepository {}

class _Profile extends Fake implements ProfileRepository {}

class _Contacts extends Fake implements ContactRepository {}

class _Chats extends Fake implements ChatRepository {}
