import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A form-level problem. Takes no space until there is one.
class AuthError extends StatelessWidget {
  const AuthError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: Motion.of(context, Motion.standard),
      curve: Motion.curve,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Semantics(
              liveRegion: true,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: Space.lg),
                padding: const EdgeInsets.all(Space.lg),
                decoration: BoxDecoration(
                  color: context.colors.errorContainer,
                  borderRadius: BorderRadius.circular(Corner.control),
                ),
                child: Text(
                  message!,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onErrorContainer,
                  ),
                ),
              ),
            ),
    );
  }
}
