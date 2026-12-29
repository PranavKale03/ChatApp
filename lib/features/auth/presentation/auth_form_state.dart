import 'dart:developer';

import 'package:kinline/features/auth/data/auth_repository.dart';
import 'package:material_ui/material_ui.dart';

/// Validation, progress and errors shared by every sign-in form.
abstract class AuthFormState<T extends StatefulWidget> extends State<T> {
  final formKey = GlobalKey<FormState>();
  bool isBusy = false;
  String? error;

  /// Runs [action] and returns whether it succeeded.
  Future<bool> run(
    Future<void> Function() action, {
    bool validate = true,
  }) async {
    if (isBusy || (validate && !formKey.currentState!.validate())) return false;
    FocusScope.of(context).unfocus();
    setState(() {
      isBusy = true;
      error = null;
    });
    String? failure;
    try {
      await action();
    } on AuthFailure catch (problem) {
      failure = problem.message;
    } catch (problem, stack) {
      // Never leave the form stuck on its spinner.
      log('Sign-in form failed', error: problem, stackTrace: stack);
      failure = AuthFailure.fromCode('unknown').message;
    }
    if (!mounted) return false;
    setState(() {
      isBusy = false;
      error = failure;
    });
    return failure == null;
  }
}
