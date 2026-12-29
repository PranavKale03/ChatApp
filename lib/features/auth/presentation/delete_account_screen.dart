import 'dart:developer';

import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/validators.dart';
import 'package:kinline/core/widgets/busy_button.dart';
import 'package:kinline/core/widgets/password_field.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:kinline/core/widgets/sheet_scaffold.dart';
import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:kinline/features/auth/presentation/auth_form_state.dart';
import 'package:kinline/features/auth/presentation/widgets/auth_error.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Says what will go, checks who is asking, then deletes the account.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends AuthFormState<DeleteAccountScreen> {
  final _password = TextEditingController();
  late final _usesPassword = context.auth.usesPassword;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() => run(() async {
    final auth = context.auth;
    final session = context.session;
    final isConfirmed = _usesPassword
        ? await auth.confirmPassword(_password.text)
        : await auth.confirmWithGoogle();
    if (!isConfirmed) return;
    try {
      await session.erase();
      await auth.deleteAccount();
    } catch (error, stack) {
      log('Account deletion stopped', error: error, stackTrace: stack);
      throw const AuthFailure(
        "Your account isn't fully deleted yet. Check your connection and "
        'try again.',
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final tints = context.chatColors;
    return PopScope(
      // Leaving halfway would look finished when it isn't.
      canPop: !isBusy,
      child: SheetScaffold(
        title: 'Delete account',
        body: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(Space.xl),
                      child: Text(
                        "This removes everything below. It can't be undone.",
                        style: context.text.titleLarge,
                      ),
                    ),
                    SectionCard(
                      child: Column(
                        children: [
                          for (final (index, (icon, tint, label)) in [
                            (
                              LucideIcons.userRound,
                              tints.lilac,
                              'Your profile and picture',
                            ),
                            (
                              LucideIcons.messagesSquare,
                              tints.coral,
                              'Messages and photos you sent, for the other '
                                  'person too',
                            ),
                            (
                              LucideIcons.usersRound,
                              tints.sun,
                              'Your people and your blocked list',
                            ),
                          ].indexed) ...[
                            if (index > 0)
                              const Divider(indent: 74, endIndent: 20),
                            ListTile(
                              minTileHeight: 64,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 6,
                              ),
                              leading: IconDot(icon, tint),
                              title: Text(label, style: context.text.bodyLarge),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(Space.xl),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AuthError(error),
                          Text(
                            _usesPassword
                                ? "Enter your password so we know it's you."
                                : 'Google will ask you to sign in, so we know '
                                      "it's you.",
                            style: context.text.bodyLarge?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.lg),
                          Form(
                            key: formKey,
                            child: _usesPassword
                                ? PasswordField(
                                    controller: _password,
                                    autofillHint: AutofillHints.password,
                                    validator: Validators.required(
                                      'Enter your password.',
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                          const SizedBox(height: Space.lg),
                          BusyButton(
                            label: 'Delete my account',
                            isBusy: isBusy,
                            isCareful: true,
                            onPressed: _delete,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
