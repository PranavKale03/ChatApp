import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Groups related rows inside a hairline outline.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
      child: Material(
        color: context.colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.card),
          side: BorderSide(color: context.colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// The tinted circle that leads a row in a [SectionCard].
class IconDot extends StatelessWidget {
  const IconDot(this.icon, this.tint, {super.key, this.size = 38});

  final IconData icon;
  final Tint tint;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: tint.fill,
    child: Icon(icon, size: size > 60 ? 34 : 20, color: tint.ink),
  );
}
