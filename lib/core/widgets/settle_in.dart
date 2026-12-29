import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Lifts a list row into place, each a beat after the one above it.
class SettleIn extends StatefulWidget {
  const SettleIn({
    super.key,
    required this.index,
    required this.animates,
    required this.child,
  });

  final int index;

  /// Read once, when the row first appears.
  final bool animates;
  final Widget child;

  @override
  State<SettleIn> createState() => _SettleInState();
}

class _SettleInState extends State<SettleIn> {
  static const _beat = 35;

  /// Rows past the first screenful move together, so no one waits for them.
  static const _lastBeat = 8;

  late final _animates = widget.animates;
  late final _index = widget.index;

  @override
  Widget build(BuildContext context) {
    if (!_animates) return widget.child;
    final delay = _beat * _index.clamp(0, _lastBeat);
    final total = delay + Motion.expressive.inMilliseconds;
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Motion.of(context, Duration(milliseconds: total)),
      curve: Interval(delay / total, 1, curve: Motion.curve),
      child: widget.child,
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, 14 * (1 - progress)),
          child: child,
        ),
      ),
    );
  }
}
