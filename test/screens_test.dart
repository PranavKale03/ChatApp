import 'package:flutter_test/flutter_test.dart';
import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/theme/theme_preference.dart';
import 'package:kinline/core/widgets/app_logo.dart';
import 'package:kinline/core/widgets/floating_nav_bar.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/auth/presentation/sign_in_screen.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/widgets/message_bubble.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/widgets/chat_tile.dart';
import 'package:kinline/features/profile/presentation/widgets/theme_switch.dart';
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
                .copyWith(textScaler: TextScaler.linear(textScale)),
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
      await show(tester, const SignInScreen(), textScale: 2, theme: theme);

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
        Scaffold(
          body: const Center(child: ThemeSwitch()),
          bottomNavigationBar: FloatingNavBar(
            selected: 0,
            onSelected: (_) {},
            destinations: const [
              FloatingNavDestination(
                icon: LucideIcons.messagesSquare,
                label: 'Chats',
                badge: 120,
              ),
              FloatingNavDestination(
                icon: LucideIcons.usersRound,
                label: 'People',
              ),
              FloatingNavDestination(
                icon: LucideIcons.settings,
                label: 'Settings',
              ),
            ],
            action: const SizedBox(),
          ),
        ),
        textScale: 2,
        theme: theme,
      );
      expect(find.text('Dark'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
    });
  }
}

class _Auth extends Fake implements AuthRepository {
  @override
  Future<void> signIn({required String email, required String password}) =>
      Future.error(AuthFailure.fromCode('invalid-credential'));
}
