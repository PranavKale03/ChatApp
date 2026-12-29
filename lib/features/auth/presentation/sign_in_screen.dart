import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/validators.dart';
import 'package:kinline/core/widgets/busy_button.dart';
import 'package:kinline/core/widgets/password_field.dart';
import 'package:kinline/features/auth/presentation/auth_form_state.dart';
import 'package:kinline/features/auth/presentation/reset_password_screen.dart';
import 'package:kinline/features/auth/presentation/sign_up_screen.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_error.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_layout.dart';
import 'package:material_ui/material_ui.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends AuthFormState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() => run(
    () => context.auth.signIn(email: _email.text, password: _password.text),
  );

  void _open(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      isWelcome: true,
      title: 'Welcome to Kinline',
      subtitle: 'Sign in to pick up where you left off.',
      children: [
        AuthError(error),
        Form(
          key: formKey,
          child: AutofillGroup(
            child: Column(
              children: [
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
                  autofillHint: AutofillHints.password,
                  validator: Validators.required('Enter your password.'),
                  onSubmitted: _signIn,
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.only(left: Space.md),
            ),
            onPressed: () => _open(ResetPasswordScreen(email: _email.text)),
            child: const Text('Forgot password?'),
          ),
        ),
        const SizedBox(height: Space.sm),
        BusyButton(label: 'Sign in', isBusy: isBusy, onPressed: _signIn),
        const SizedBox(height: Space.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: isBusy
                ? null
                : () => run(context.auth.signInWithGoogle, validate: false),
            icon: Image.asset('assets/images/google.png', height: 20),
            label: const Text('Continue with Google'),
          ),
        ),
        const SizedBox(height: Space.xl),
        Center(
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'New here?',
                style: context.text.bodyLarge?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              TextButton(
                onPressed: () => _open(const SignUpScreen()),
                child: const Text('Create an account'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
