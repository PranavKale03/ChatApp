import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Search on the plum band of a [HomePage].
class SearchField extends StatelessWidget {
  const SearchField({super.key, required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final ink = context.chatColors.onBand;
    final quiet = ink.withValues(alpha: 0.78);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Corner.control),
      borderSide: BorderSide(color: color),
    );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        controller: controller,
        textInputAction: TextInputAction.search,
        autocorrect: false,
        cursorColor: ink,
        style: context.text.bodyLarge?.copyWith(color: ink),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: context.text.bodyLarge?.copyWith(color: quiet),
          fillColor: ink.withValues(alpha: 0.14),
          contentPadding: const EdgeInsets.symmetric(vertical: Space.md),
          enabledBorder: border(Colors.transparent),
          focusedBorder: border(quiet),
          prefixIcon: Icon(LucideIcons.search, size: 20, color: quiet),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: controller.clear,
                  icon: Icon(LucideIcons.x, size: 20, color: ink),
                ),
        ),
      ),
    );
  }
}
