import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.autofillHint,
    this.validator,
    this.onSubmitted,
    this.helperText,
  });

  final TextEditingController controller;
  final String autofillHint;
  final FormFieldValidator<String>? validator;
  final VoidCallback? onSubmitted;
  final String? helperText;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isHidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _isHidden,
      autofillHints: [widget.autofillHint],
      textInputAction: TextInputAction.done,
      validator: widget.validator,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: 'Password',
        helperText: widget.helperText,
        suffixIcon: IconButton(
          tooltip: _isHidden ? 'Show password' : 'Hide password',
          onPressed: () => setState(() => _isHidden = !_isHidden),
          icon: Icon(_isHidden ? LucideIcons.eye : LucideIcons.eyeOff),
        ),
      ),
    );
  }
}
