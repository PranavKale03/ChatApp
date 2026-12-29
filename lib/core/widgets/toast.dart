import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

enum Tone { success, problem, info }

typedef ToastAction = ({String label, VoidCallback onPressed});

/// A short message on a pill in the band's colour.
class Toast extends StatelessWidget {
  const Toast({
    super.key,
    required this.message,
    required this.tone,
    this.action,
  });

  final String message;
  final Tone tone;
  final ToastAction? action;

  @override
  Widget build(BuildContext context) {
    final isDark = context.colors.brightness == Brightness.dark;
    final tints = context.chatColors;
    final (icon, tint) = switch (tone) {
      Tone.success => (LucideIcons.check, tints.mint),
      Tone.problem => (LucideIcons.triangleAlert, tints.coral),
      Tone.info => (LucideIcons.info, tints.sun),
    };
    // Beside large text, the action would leave no room for the message.
    final isLarge = MediaQuery.textScalerOf(context).scale(16) > 22;
    final text = Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Text(
        message,
        style: context.text.titleSmall?.copyWith(color: tints.onBand),
      ),
    );
    final button = switch (action) {
      null => null,
      (:final label, :final onPressed) => TextButton(
        style: TextButton.styleFrom(
          foregroundColor: isDark
              ? context.colors.primary
              : context.colors.inversePrimary,
          padding: EdgeInsets.symmetric(horizontal: isLarge ? 0 : Space.lg),
        ),
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          onPressed();
        },
        child: Text(label),
      ),
    };
    return Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56, maxWidth: 480),
        decoration: BoxDecoration(
          color: isDark ? context.colors.surfaceContainerHigh : tints.band,
          borderRadius: BorderRadius.circular(Corner.control),
          // Shadows don't show on black, so there it gets an edge instead.
          border: isDark
              ? Border.all(color: context.colors.surfaceContainerHighest)
              : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              10,
              Space.xs,
              action == null || isLarge ? Space.xl : Space.xs,
              Space.xs,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TweenAnimationBuilder(
                  tween: Tween(begin: 0.4, end: 1.0),
                  duration: Motion.of(context, Motion.expressive),
                  curve: Motion.curve,
                  builder: (_, scale, child) =>
                      Transform.scale(scale: scale, child: child),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: tint.fill,
                    child: Icon(icon, size: 20, color: tint.ink),
                  ),
                ),
                const SizedBox(width: Space.md),
                Flexible(
                  child: isLarge
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [text, ?button],
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(child: text),
                            ?button,
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
