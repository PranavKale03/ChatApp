import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/app/opening.dart';
import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/theme/theme_preference.dart';
import 'package:kinline/core/widgets/app_logo.dart';
import 'package:kinline/core/widgets/glass_tab_bar.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/auth/presentation/delete_account_screen.dart';
import 'package:kinline/features/auth/presentation/reset_password_screen.dart';
import 'package:kinline/features/auth/presentation/sign_in_screen.dart';
import 'package:kinline/features/auth/presentation/sign_up_screen.dart';
import 'package:kinline/features/auth/presentation/verify_email_screen.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/widgets/message_bubble.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/widgets/chat_tile.dart';
import 'package:kinline/features/contacts/presentation/widgets/person_tile.dart';
import 'package:kinline/features/intro/presentation/intro_screen.dart';
import 'package:kinline/features/profile/presentation/contact_profile_screen.dart';
import 'package:kinline/features/profile/presentation/widgets/theme_picker.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double textScale = 1,
    ThemeData? theme,
    AuthRepository? auth,
  }) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      SessionScope(
        auth: auth ?? _Auth(),
        theme: ThemePreference(),
        session: null,
        child: MaterialApp(
          theme: theme ?? AppTheme.light,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: _AndroidTextScaler(textScale)),
            child: child!,
          ),
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('sign-in explains empty fields, then failed sign-ins', (
    tester,
  ) async {
    await show(tester, const SignInScreen());
    final signIn = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    expect(find.text('Enter an email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'a@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'wrong');
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    expect(find.textContaining("don't match"), findsOneWidget);
  });

  testWidgets('an unexpected error frees the form', (tester) async {
    await show(tester, const SignInScreen(), auth: _BrokenAuth());
    await tester.enterText(find.byType(TextFormField).first, 'a@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'secret');
    final signIn = find.widgetWithText(FilledButton, 'Sign in');
    await tester.ensureVisible(signIn);
    await tester.tap(signIn);
    await tester.pumpAndSettle();
    expect(find.textContaining('Something went wrong'), findsOneWidget);
    expect(tester.widget<FilledButton>(signIn).enabled, isTrue);
  });

  testWidgets('the intro moves on, back, and ends', (tester) async {
    var isDone = false;
    await show(tester, IntroScreen(onDone: () => isDone = true));
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('All you need is an email'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('One place for your people'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(isDone, isFalse);
    await tester.tap(find.text('Get started'));
    expect(isDone, isTrue);
  });

  testWidgets('the opening waits for the app, then leaves', (tester) async {
    for (final reduced in [false, true]) {
      var isRevealed = false;
      Widget opening({required bool isReady}) => MediaQuery(
        key: ValueKey(reduced),
        data: MediaQueryData(disableAnimations: reduced),
        child: Opening(
          isReady: isReady,
          onReveal: () => isRevealed = true,
          child: const SizedBox.expand(),
        ),
      );
      await tester.pumpWidget(opening(isReady: false));
      await tester.pumpAndSettle();
      expect(isRevealed, isFalse);
      expect(find.text('Kinline'), findsOneWidget);
      await tester.pumpWidget(opening(isReady: true));
      await tester.pumpAndSettle();
      expect(isRevealed, isTrue);
      expect(find.text('Kinline'), findsNothing);
    }
  });

  testWidgets('the logo assembles, or appears at once with reduced motion', (
    tester,
  ) async {
    for (final reduced in [false, true]) {
      await tester.pumpWidget(
        MediaQuery(
          key: ValueKey(reduced),
          data: MediaQueryData(disableAnimations: reduced),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: AppLogo(animate: true),
          ),
        ),
      );
      expect(tester.hasRunningAnimations, !reduced);
      await tester.pumpAndSettle();
    }
  });

  // An overflow anywhere fails these.
  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('large text fits, $name', (tester) async {
      for (final screen in [
        IntroScreen(onDone: () {}),
        const SignInScreen(),
        const SignUpScreen(),
        const ResetPasswordScreen(),
        const VerifyEmailScreen(email: 'someone.long@example.com'),
        const DeleteAccountScreen(),
      ]) {
        await show(tester, screen, textScale: 2, theme: theme);
      }

      final message = Message(
        id: '1',
        fromId: 'me',
        toId: 'peer',
        body: 'A long message that needs to wrap across several lines of text',
        sentAt: DateTime(2020, 12, 30, 23, 59),
      );
      const peer = UserProfile(
        id: 'peer',
        name: 'Someone With A Particularly Long Name',
        email: 'someone@example.com',
        isOnline: true,
      );
      await show(
        tester,
        Scaffold(
          body: Column(
            children: [
              ChatTile(
                thread: ChatThread(
                  peer: peer,
                  lastMessage: message,
                  unread: 120,
                ),
                myId: 'me',
                onTap: () {},
              ),
              MessageBubble(
                message: message,
                isMine: true,
                endsGroup: true,
                onLongPress: () {},
              ),
            ],
          ),
        ),
        textScale: 2,
        theme: theme,
      );
      expect(find.text('99+'), findsOneWidget);

      await show(
        tester,
        ContactProfileScreen(
          profile: UserProfile(
            id: 'peer',
            name: peer.name,
            email: 'someone.with.a.long.address@example.com',
            createdAt: DateTime(2020, 12, 30),
            lastActive: DateTime(2020, 12, 30, 23, 59),
          ),
        ),
        textScale: 2,
        theme: theme,
      );
      Object? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') copied = call.arguments;
          return null;
        },
      );
      final copy = find.bySemanticsLabel(RegExp('Copy email'));
      await tester.ensureVisible(copy);
      await tester.tap(copy);
      await tester.pumpAndSettle();
      expect(copied, {'text': 'someone.with.a.long.address@example.com'});
      expect(find.bySemanticsLabel(RegExp('Copied')), findsOneWidget);

      await show(
        tester,
        Scaffold(
          body: const Center(child: ThemePicker()),
          bottomNavigationBar: GlassTabBar(
            selected: 0,
            onSelected: (_) {},
            tabs: const [
              GlassTab(
                icon: LucideIcons.messagesSquare,
                label: 'Chats',
                badge: 120,
              ),
              GlassTab(icon: LucideIcons.usersRound, label: 'People'),
              GlassTab(icon: LucideIcons.settings, label: 'Settings'),
            ],
            action: const SizedBox(),
          ),
        ),
        textScale: 2,
        theme: theme,
      );
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);

      await show(
        tester,
        Scaffold(
          body: Builder(
            builder: (context) => Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 120,
                height: PersonTile.heightOf(context),
                child: PersonTile(person: peer, onTap: () {}),
              ),
            ),
          ),
        ),
        textScale: 2,
        theme: theme,
      );
      expect(find.text(peer.name), findsOneWidget);
    });
  }
}

/// Like Android 14, enlarges small text more than text that is already large.
class _AndroidTextScaler extends TextScaler {
  const _AndroidTextScaler(this.textScaleFactor);

  @override
  final double textScaleFactor;

  @override
  double scale(double fontSize) =>
      fontSize + (textScaleFactor - 1) * fontSize.clamp(0, 14);
}

class _Auth extends Fake implements AuthRepository {
  @override
  bool get usesPassword => true;

  @override
  Future<bool> checkVerified() async => false;

  @override
  Future<void> sendVerification() async {}

  @override
  Future<void> signIn({required String email, required String password}) =>
      Future.error(AuthFailure.fromCode('invalid-credential'));
}

class _BrokenAuth extends Fake implements AuthRepository {
  @override
  Future<void> signIn({required String email, required String password}) =>
      Future.error(StateError('unexpected'));
}
