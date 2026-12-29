import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/validators.dart';
import 'package:kinline/core/widgets/busy_button.dart';
import 'package:kinline/core/widgets/password_field.dart';
import 'package:kinline/features/auth/presentation/auth_form_state.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_error.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_layout.dart';
import 'package:material_ui/material_ui.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends AuthFormState<SignUpScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signUp() => run(
    () => context.auth.signUp(
      name: _name.text,
      email: _email.text,
      password: _password.text,
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Create your account',
      subtitle: 'People will find you by your email. No phone number needed.',
      children: [
        AuthError(error),
        Form(
          key: formKey,
          child: AutofillGroup(
            child: Column(
              children: [
                TextFormField(
                  controller: _name,
                  autofillHints: const [AutofillHints.name],
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: Validators.required('Enter your name.'),
                  decoration: const InputDecoration(labelText: 'Your name'),
                ),
                const SizedBox(height: Space.lg),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: Space.lg),
                PasswordField(
                  controller: _password,
                  autofillHint: AutofillHints.newPassword,
                  helperText: 'At least 8 characters',
                  validator: Validators.newPassword,
                  onSubmitted: _signUp,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.xl),
        BusyButton(label: 'Create account', isBusy: isBusy, onPressed: _signUp),
      ],
    );
  }
}
