import 'dart:ui';

import 'package:kinline/core/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Frosted glass that floats over the page and lets its colours through.
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.radius,
    this.opacity = 0.45,
    required this.child,
  });

  final double radius;

  /// How solid it is. Raise it where people read more than a label.
  final double opacity;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = colors.brightness == Brightness.dark;
    final fill = isDark ? colors.surfaceContainer : colors.surface;
    final corners = BorderRadius.circular(radius);
    return CustomPaint(
      painter: _GlassShadow(
        Colors.black.withValues(alpha: isDark ? 0.6 : 0.14),
        radius,
      ),
      child: ClipRRect(
        borderRadius: corners,
        child: BackdropFilter(
          filter: ImageFilter.compose(
            // Blurring last keeps it smooth. The other way round shows blocks.
            outer: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            inner: isDark ? _darkVibrancy : _lightVibrancy,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: corners,
              // Light catches the top of the glass.
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(
                    fill,
                    Colors.white,
                    0.16,
                  )!.withValues(alpha: opacity + 0.05),
                  fill.withValues(alpha: opacity - 0.05),
                ],
              ),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.08),
              ),
            ),
            // Buttons on the glass need somewhere to draw their ripples.
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}

/// Glass deepens the colours behind it. In the dark it also dims them, so the
/// text on it stays readable over a bright avatar.
final _lightVibrancy = _vibrancy(saturation: 1.6, brightness: 1);
final _darkVibrancy = _vibrancy(saturation: 1.6, brightness: 0.7);

ColorFilter _vibrancy({
  required double saturation,
  required double brightness,
}) {
  final keep = saturation * brightness;
  final mix = (1 - saturation) * brightness;
  final (r, g, b) = (0.213 * mix, 0.715 * mix, 0.072 * mix);
  return ColorFilter.matrix([
    ...[r + keep, g, b, 0, 0],
    ...[r, g + keep, b, 0, 0],
    ...[r, g, b + keep, 0, 0],
    ...[0, 0, 0, 1, 0],
  ]);
}

/// A shadow around the glass only. One behind it would show through the glass.
class _GlassShadow extends CustomPainter {
  const _GlassShadow(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final glass = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final outside = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(64))
      ..addRRect(glass);
    final shadow = BoxShadow(color: color, blurRadius: 24);
    canvas
      ..clipPath(outside)
      ..drawRRect(glass.shift(const Offset(0, 8)), shadow.toPaint());
  }

  @override
  bool shouldRepaint(_GlassShadow old) =>
      old.color != color || old.radius != radius;
}
