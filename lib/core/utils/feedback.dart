import 'package:material_ui/material_ui.dart';

extension FeedbackContext on BuildContext {
  void showMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }
}
