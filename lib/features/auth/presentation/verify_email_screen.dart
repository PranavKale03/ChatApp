import 'dart:async';

import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/busy_button.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/auth/presentation/auth_form_state.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_error.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_layout.dart';
import 'package:material_ui/material_ui.dart';

/// Stands between a new account and the app until its email is confirmed.
/// The app moves on by itself once it is.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key, required this.email});

  final String email;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends AuthFormState<VerifyEmailScreen> {
  late final _lifecycle = AppLifecycleListener(onResume: _checkQuietly);
  Timer? _untilResend;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _checkQuietly();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _untilResend?.cancel();
    super.dispose();
  }

  void _checkQuietly() => context.auth.checkVerified().ignore();

  Future<void> _check() => run(validate: false, () async {
    if (!await context.auth.checkVerified()) {
      throw const AuthFailure(
        'Not confirmed yet. Open the link in the email, then try again.',
      );
    }
  });

  Future<void> _resend() async {
    final isSent = await run(validate: false, context.auth.sendVerification);
    if (!isSent || !mounted) return;
    setState(() {
      _untilResend = Timer(
        const Duration(seconds: 30),
        () => setState(() => _untilResend = null),
      );
    });
    context.showMessage(
      'Link sent. Check your spam folder too.',
      tone: Tone.success,
    );
  }

  @override
  Widget build(BuildContext context) {
    final canResend = !isBusy && _untilResend == null;
    return AuthLayout(
      isWelcome: true,
      title: 'Check your email',
      subtitle:
          'Open the link we sent to ${widget.email}, then come back here.',
      children: [
        AuthError(error),
        BusyButton(
          label: "I've opened the link",
          isBusy: isBusy,
          onPressed: _check,
        ),
        const SizedBox(height: Space.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: canResend ? _resend : null,
            child: Text(_untilResend == null ? 'Send it again' : 'Link sent'),
          ),
        ),
        const SizedBox(height: Space.md),
        Center(
          child: TextButton(
            onPressed: isBusy ? null : context.auth.signOut,
            child: const Text('Use a different email'),
          ),
        ),
      ],
    );
  }
}
