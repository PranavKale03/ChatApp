import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Pops up above the composer once the newest messages are out of sight.
class JumpToNewest extends StatelessWidget {
  const JumpToNewest({
    super.key,
    required this.scroll,
    required this.onPressed,
  });

  final ScrollController scroll;
  final VoidCallback onPressed;

  static const _threshold = 320.0;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: Space.md,
      bottom: MediaQuery.paddingOf(context).bottom + Space.md,
      child: ListenableBuilder(
        listenable: scroll,
        builder: (context, _) {
          final isAway = scroll.hasClients && scroll.offset > _threshold;
          return ExcludeSemantics(
            excluding: !isAway,
            child: IgnorePointer(
              ignoring: !isAway,
              child: AnimatedScale(
                scale: isAway ? 1 : 0,
                duration: Motion.of(context, Motion.standard),
                curve: Motion.curve,
                child: IconButton(
                  tooltip: 'Go to newest message',
                  onPressed: onPressed,
                  style: IconButton.styleFrom(
                    minimumSize: const Size.square(48),
                    backgroundColor: context.colors.surfaceContainerLowest,
                    foregroundColor: context.colors.onSurface,
                    side: BorderSide(color: context.colors.outlineVariant),
                    elevation: 3,
                    shadowColor: Colors.black38,
                  ),
                  icon: const Icon(LucideIcons.arrowDown, size: 22),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
