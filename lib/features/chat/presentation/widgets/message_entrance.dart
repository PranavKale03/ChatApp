import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Grows a new message out of its sender's side. History appears at once.
class MessageEntrance extends StatefulWidget {
  const MessageEntrance({
    super.key,
    required this.isArriving,
    required this.isMine,
    required this.child,
  });

  final bool Function() isArriving;
  final bool isMine;
  final Widget child;

  @override
  State<MessageEntrance> createState() => _MessageEntranceState();
}

class _MessageEntranceState extends State<MessageEntrance> {
  late final bool _animates = widget.isArriving();

  @override
  Widget build(BuildContext context) {
    if (!_animates) return widget.child;
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Motion.of(context, Motion.standard),
      curve: Motion.curve,
      child: widget.child,
      builder: (context, progress, child) => ClipRect(
        clipBehavior: progress < 1 ? Clip.hardEdge : Clip.none,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: progress,
          child: Opacity(
            opacity: progress,
            child: Transform.scale(
              scale: 0.85 + 0.15 * progress,
              alignment: widget.isMine
                  ? Alignment.bottomRight
                  : Alignment.bottomLeft,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
