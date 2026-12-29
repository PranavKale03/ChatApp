import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/app/session.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/theme/theme_preference.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/empty_art.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/core/widgets/photo_source_sheet.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/auth/presentation/delete_account_screen.dart';
import 'package:kinline/features/auth/presentation/verify_email_screen.dart';
import 'package:kinline/features/chat/data/chat_repository.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/wallpaper_sheet.dart';
import 'package:kinline/features/contacts/data/contact_repository.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/block_person.dart';
import 'package:kinline/features/contacts/presentation/new_chat_sheet.dart';
import 'package:kinline/features/contacts/presentation/report_sheet.dart';
import 'package:kinline/features/notifications/data/notification_repository.dart';
import 'package:kinline/features/profile/data/profile_repository.dart';
import 'package:kinline/features/profile/presentation/avatar_picker_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _peer = UserProfile(id: 'peer', name: 'Dev', email: 'dev@example.com');

/// Everything the app asked its repositories to do, in order.
final _calls = <String>[];

void main() {
  setUp(() {
    _calls.clear();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  Future<void> show(
    WidgetTester tester,
    Widget home, {
    double textScale = 1,
    ThemeData? theme,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 900)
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
          notifications: _Notifications(),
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
    await tester.pumpAndSettle();
  }

  Widget button(void Function(BuildContext context) onPressed) => Scaffold(
    body: Builder(
      builder: (context) => TextButton(
        onPressed: () => onPressed(context),
        child: const Text('Go'),
      ),
    ),
  );

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  testWidgets('deleting erases the data first, then the account', (
    tester,
  ) async {
    await show(tester, const DeleteAccountScreen());
    await tap(tester, 'Delete my account');
    expect(find.text('Enter your password.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'wrong');
    await tap(tester, 'Delete my account');
    expect(find.textContaining("password isn't right"), findsOneWidget);
    expect(_calls, isEmpty);

    await tester.enterText(find.byType(TextField), 'right');
    await tap(tester, 'Delete my account');
    expect(_calls, [
      'erase messages a',
      'forget a',
      'erase messages b',
      'forget b',
      'erase blocked',
      'erase devices',
      'erase profile',
      'delete account',
    ]);
  });

  testWidgets('blocking asks first, and can be undone', (tester) async {
    await show(tester, button((context) => blockPerson(context, _peer)));
    await tap(tester, 'Go');
    await tap(tester, 'Cancel');
    expect(_calls, isEmpty);
    await tap(tester, 'Go');
    await tap(tester, 'Block');
    expect(_calls, ['block peer']);
    await tap(tester, 'Undo');
    expect(_calls, ['block peer', 'unblock peer']);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a report needs a reason and blocks unless told not to', (
    tester,
  ) async {
    await show(
      tester,
      button(
        (context) => reportPerson(
          context,
          _peer,
          message: Message(
            id: '7',
            fromId: 'peer',
            toId: 'me',
            body: 'Buy this',
            sentAt: DateTime(2026),
          ),
        ),
      ),
      textScale: 2,
    );
    await tap(tester, 'Go');
    await tap(tester, 'Send report');
    expect(_calls, isEmpty);
    await tap(tester, 'Spam or a scam');
    await tap(tester, 'Send report');
    expect(_calls, ['report peer spam 7', 'block peer']);

    _calls.clear();
    await tap(tester, 'Go');
    await tap(tester, 'Something else');
    await tap(tester, 'Block them too');
    await tap(tester, 'Send report');
    expect(_calls, ['report peer other 7']);
  });

  testWidgets('an unconfirmed email is explained and can be resent', (
    tester,
  ) async {
    await show(tester, const VerifyEmailScreen(email: 'me@example.com'));
    await tap(tester, "I've opened the link");
    expect(find.textContaining('Not confirmed yet'), findsOneWidget);
    await tap(tester, 'Send it again');
    expect(_calls, ['send link']);
    // Can't be sent again straight away.
    await tap(tester, 'Link sent');
    expect(_calls, ['send link']);
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('Send it again'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('empty scenes come to rest, and fit large text', (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      for (final art in const [
        EmptyArt.chats(),
        EmptyArt.people(),
        EmptyArt.caughtUp(),
        EmptyArt.asleep(),
        EmptyArt.noMatch(),
        EmptyArt.safe(),
        EmptyArt.disconnected(),
        EmptyArt.hello(_peer),
      ]) {
        await show(
          tester,
          Scaffold(
            body: EmptyState(
              key: UniqueKey(),
              art: art,
              title: 'Nothing here',
              body: 'Here is what to do about it.',
            ),
          ),
          textScale: 2,
          theme: theme,
        );
        // Settling above means the breathing stops. A tap starts it again.
        await tester.tap(find.byType(EmptyArt));
        await tester.pump();
        expect(tester.hasRunningAnimations, isTrue);
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('sheets and dialogs fit large text', (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      for (final open in <void Function(BuildContext)>[
        (context) => blockPerson(context, _peer),
        startNewChat,
        pickPhotos,
        showWallpaperSheet,
        (context) =>
            showAvatarPicker(context, current: const AvatarDesign(0, 0)),
      ]) {
        await show(tester, button(open), textScale: 2, theme: theme);
        await tap(tester, 'Go');
        expect(find.byType(BandLeaves), findsOneWidget);
        Navigator.of(tester.element(find.byType(BandLeaves))).pop();
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('a toast fits large text, and announces itself', (tester) async {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      for (final tone in Tone.values) {
        await show(
          tester,
          button(
            (context) => context.showMessage(
              'A message that is long enough to need a few lines of text',
              tone: tone,
              action: (label: 'Try again', onPressed: () {}),
            ),
          ),
          textScale: 2,
          theme: theme,
        );
        await tap(tester, 'Go');
        expect(
          tester.getSize(find.widgetWithText(TextButton, 'Try again')).height,
          greaterThanOrEqualTo(48),
        );
        await tap(tester, 'Try again');
        expect(find.byType(Toast), findsNothing);
      }
    }
  });
}

class _Auth extends Fake implements AuthRepository {
  @override
  bool get usesPassword => true;

  @override
  Future<bool> confirmPassword(String password) async => password == 'right'
      ? true
      : throw const AuthFailure("That password isn't right. Try again.");

  @override
  Future<void> deleteAccount() async => _calls.add('delete account');

  @override
  Future<bool> checkVerified() async => false;

  @override
  Future<void> sendVerification() async => _calls.add('send link');
}

class _Contacts extends Fake implements ContactRepository {
  @override
  Future<void> block(String id) async => _calls.add('block $id');

  @override
  Future<void> unblock(String id) async => _calls.add('unblock $id');

  @override
  Future<void> report(
    String id, {
    required ReportReason reason,
    required String details,
    Message? message,
  }) async => _calls.add('report $id ${reason.name} ${message?.id}');

  @override
  Future<Set<String>> everyone() async => {'a', 'b'};

  @override
  Future<void> forget(String id) async => _calls.add('forget $id');

  @override
  Future<void> eraseBlocked() async => _calls.add('erase blocked');
}

class _Chats extends Fake implements ChatRepository {
  @override
  Future<void> eraseSent(String peerId) async =>
      _calls.add('erase messages $peerId');
}

class _Notifications extends Fake implements NotificationRepository {
  @override
  Future<void> erase() async => _calls.add('erase devices');

  @override
  Future<void> forget(String peerId) async {}
}

class _Profile extends Fake implements ProfileRepository {
  @override
  Future<void> erase() async => _calls.add('erase profile');
}
