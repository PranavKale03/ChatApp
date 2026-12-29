import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/toast.dart';
import 'package:material_ui/material_ui.dart';

export 'package:kinline/core/widgets/toast.dart' show Toast, ToastAction, Tone;

extension FeedbackContext on BuildContext {
  void showMessage(String message, {required Tone tone, ToastAction? action}) {
    final needsTime =
        action != null ||
        message.length > 60 ||
        MediaQuery.accessibleNavigationOf(this);
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          // The messenger queues, swipes away and announces. Toast is the look.
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          clipBehavior: Clip.none,
          duration: Duration(seconds: needsTime ? 7 : 4),
          content: Toast(message: message, tone: tone, action: action),
        ),
      );
  }

  /// Asks a question, usually before something that can't easily be taken
  /// back. [art] fills the circle at the top.
  Future<bool> confirm({
    required Widget art,
    required String title,
    required String body,
    required String action,
    String cancel = 'Cancel',
    bool isCareful = true,
  }) async =>
      await showDialog<bool>(
        context: this,
        builder: (_) => BrandDialog(
          art: art,
          title: title,
          body: body,
          action: action,
          cancel: cancel,
          isCareful: isCareful,
        ),
      ) ??
      false;
}
