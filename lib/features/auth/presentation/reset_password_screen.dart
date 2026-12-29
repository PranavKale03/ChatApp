import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/utils/validators.dart';
import 'package:kinline/core/widgets/busy_button.dart';
import 'package:kinline/features/auth/presentation/auth_form_state.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_error.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_layout.dart';
import 'package:material_ui/material_ui.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.email = ''});

  final String email;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends AuthFormState<ResetPasswordScreen> {
  late final _email = TextEditingController(text: widget.email);

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final sent = await run(() => context.auth.sendPasswordReset(_email.text));
    if (!sent || !mounted) return;
    context.showMessage(
      'If ${_email.text.trim()} has an account, a reset link is on its way.',
      tone: Tone.info,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Reset your password',
      subtitle: "Enter your email and we'll send a link to set a new one.",
      children: [
        AuthError(error),
        Form(
          key: formKey,
          child: TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            autocorrect: false,
            validator: Validators.email,
            onFieldSubmitted: (_) => _send(),
            decoration: const InputDecoration(labelText: 'Email'),
          ),
        ),
        const SizedBox(height: Space.xl),
        BusyButton(label: 'Send reset link', isBusy: isBusy, onPressed: _send),
      ],
    );
  }
}
