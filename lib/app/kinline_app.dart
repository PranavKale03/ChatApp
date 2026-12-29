import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:kinline/app/home_shell.dart';
import 'package:kinline/app/opening.dart';
import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/theme/theme_preference.dart';
import 'package:kinline/features/auth/presentation/sign_in_screen.dart';
import 'package:kinline/features/auth/presentation/verify_email_screen.dart';
import 'package:kinline/features/intro/data/intro_preference.dart';
import 'package:kinline/features/intro/presentation/intro_screen.dart';
import 'package:material_ui/material_ui.dart';

class KinlineApp extends StatefulWidget {
  const KinlineApp({
    super.key,
    required this.services,
    required this.theme,
    required this.intro,
  });

  final AppServices services;
  final ThemePreference theme;
  final IntroPreference intro;

  @override
  State<KinlineApp> createState() => _KinlineAppState();
}

class _KinlineAppState extends State<KinlineApp> with WidgetsBindingObserver {
  late final Stream<User?> _users = widget.services.auth.watchUser();
  UserSession? _session;
  bool _isRevealed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final profile = _session?.profile;
    if (state == AppLifecycleState.resumed) {
      profile?.setOnline(true).ignore();
    } else if (state == AppLifecycleState.paused) {
      profile?.setOnline(false).ignore();
    }
  }

  /// Opens only once the email is confirmed.
  UserSession? _sessionFor(User? account) {
    final user = account?.emailVerified ?? false ? account : null;
    if (user?.uid != _session?.userId) {
      _session = user == null ? null : widget.services.openSession(user);
      _session?.start();
    }
    return _session;
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _users,
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final user = snapshot.data;
        final session = _sessionFor(user);
        return Opening(
          isReady: !isLoading,
          onReveal: () => setState(() => _isRevealed = true),
          child: SessionScope(
            // A new key drops every open screen when the account changes.
            key: ValueKey(user?.uid),
            auth: widget.services.auth,
            theme: widget.theme,
            session: session,
            child: ValueListenableBuilder(
              valueListenable: widget.theme,
              builder: (context, mode, _) => MaterialApp(
                title: 'Kinline',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: mode,
                themeAnimationDuration: Motion.of(context, Motion.expressive),
                builder: (context, child) => AnnotatedRegion(
                  value: Theme.of(context).brightness == Brightness.dark
                      ? SystemUiOverlayStyle.light
                      : SystemUiOverlayStyle.dark,
                  child: child!,
                ),
                home: session != null
                    ? const HomeShell()
                    // Waits for the opening, so its entrance can be seen.
                    : _isRevealed
                    ? user == null
                          ? _buildSignedOut()
                          : VerifyEmailScreen(email: user.email ?? '')
                    : const _Band(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSignedOut() {
    return ValueListenableBuilder(
      valueListenable: widget.intro,
      builder: (context, isSeen, _) => AnimatedSwitcher(
        duration: Motion.of(context, Motion.expressive),
        child: isSeen
            ? const SignInScreen()
            : IntroScreen(onDone: widget.intro.finish),
      ),
    );
  }
}

class _Band extends StatelessWidget {
  const _Band();

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: context.chatColors.band);
}
