import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Turns an icon into place the moment it becomes selected.
class SelectTurn extends StatelessWidget {
  const SelectTurn({
    super.key,
    required this.isSelected,
    required this.child,
    this.turns = 0.12,
  });

  final bool isSelected;

  /// How far back the turn starts, in full rotations.
  final double turns;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      // Unselected icons rest at 1 too, so only becoming selected moves them.
      key: ValueKey(isSelected),
      tween: Tween(begin: isSelected ? 0.0 : 1.0, end: 1.0),
      duration: Motion.of(context, Motion.expressive),
      curve: Motion.curve,
      child: child,
      builder: (context, progress, child) => Transform.rotate(
        angle: (progress - 1) * turns * 6.283,
        child: Transform.scale(scale: 0.8 + 0.2 * progress, child: child),
      ),
    );
  }
}
