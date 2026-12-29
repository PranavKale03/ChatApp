import 'dart:math';

import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:material_ui/material_ui.dart';

/// Draws an [AvatarDesign] in a circle, sharp at any size.
class AvatarArt extends StatelessWidget {
  const AvatarArt(this.design, {super.key});

  final AvatarDesign design;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.infinite, painter: _AvatarPainter(design));
}

/// Draws [design] without a widget, for a picture outside the app.
void paintAvatar(Canvas canvas, Size size, AvatarDesign design) =>
    _AvatarPainter(design).paint(canvas, size);

typedef _Palette = ({Color ground, Color main, Color accent, Color spark});

const _palettes = <_Palette>[
  (
    ground: Color(0xFFFFD3CB),
    main: Color(0xFFF26D6D),
    accent: Color(0xFF6A3D8F),
    spark: Color(0xFFFFC24B),
  ),
  (
    ground: Color(0xFFC3E7FA),
    main: Color(0xFF3C9BD9),
    accent: Color(0xFFFFC24B),
    spark: Color(0xFFF26D6D),
  ),
  (
    ground: Color(0xFFFFE3A6),
    main: Color(0xFFF5A32B),
    accent: Color(0xFF2FA57C),
    spark: Color(0xFFF26D6D),
  ),
  (
    ground: Color(0xFFBFECD9),
    main: Color(0xFF2FA57C),
    accent: Color(0xFFF47C6E),
    spark: Color(0xFFFFD36B),
  ),
  (
    ground: Color(0xFFDFD3FB),
    main: Color(0xFF7A55C7),
    accent: Color(0xFFFF8F7A),
    spark: Color(0xFF3FC1A0),
  ),
];

/// Everything is drawn on a 100-unit square around a centre at 0, 0.
class _AvatarPainter extends CustomPainter {
  const _AvatarPainter(this.design);

  final AvatarDesign design;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = _palettes[design.palette];
    final main = Paint()..color = colors.main;
    final accent = Paint()..color = colors.accent;
    final spark = Paint()..color = colors.spark;
    final ground = Paint()..color = colors.ground;

    canvas
      ..translate(size.width / 2, size.height / 2)
      ..scale(size.shortestSide / 100)
      ..clipPath(
        Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: 50)),
      )
      ..drawPaint(ground);

    void dot(double x, double y, double radius, Paint paint) =>
        canvas.drawCircle(Offset(x, y), radius, paint);
    void ring(double radius, double width, Paint paint) => canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = paint.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
    void pill(double x, double y, double w, double h, Paint paint) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, y), width: w, height: h),
            Radius.circular(min(w, h) / 2),
          ),
          paint,
        );
    void wedge(double x, double y, double r, int from, int turns, Paint p) =>
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, y), radius: r),
          from * pi / 2,
          turns * pi / 2,
          true,
          p,
        );
    void turned(double turns, VoidCallback draw) {
      canvas
        ..save()
        ..rotate(turns * 2 * pi);
      draw();
      canvas.restore();
    }

    switch (design.shape) {
      case 0: // Sunrise
        dot(0, -4, 22, spark);
        canvas.drawRect(const Rect.fromLTRB(-50, 8, 50, 50), main);
        pill(0, 22, 44, 7, accent);
      case 1: // Four petals
        for (var i = 0; i < 4; i++) {
          turned(i / 4, () => _petal(canvas, 34, i.isEven ? main : accent));
        }
        dot(0, 0, 7, spark);
      case 2: // Target
        dot(0, 0, 38, main);
        dot(0, 0, 25, spark);
        dot(0, 0, 12, accent);
      case 3: // Pinwheel
        wedge(-32, 0, 32, 3, 1, main);
        wedge(0, -32, 32, 0, 1, accent);
        wedge(32, 0, 32, 1, 1, main);
        wedge(0, 32, 32, 2, 1, spark);
      case 4: // Two meeting
        dot(-13, 0, 25, main);
        dot(13, 0, 25, accent);
        canvas.drawPath(
          Path.combine(
            PathOperation.intersect,
            Path()..addOval(
              Rect.fromCircle(center: const Offset(-13, 0), radius: 25),
            ),
            Path()..addOval(
              Rect.fromCircle(center: const Offset(13, 0), radius: 25),
            ),
          ),
          spark,
        );
      case 5: // Rainbow
        wedge(0, 20, 42, 2, 2, main);
        wedge(0, 20, 30, 2, 2, spark);
        wedge(0, 20, 18, 2, 2, accent);
      case 6: // Slanted pills
        turned(-1 / 8, () {
          pill(-6, -21, 56, 15, main);
          pill(8, 0, 56, 15, accent);
          pill(-6, 21, 56, 15, spark);
        });
      case 7: // Slipped halves
        wedge(-9, -2, 27, 2, 2, main);
        wedge(9, 2, 27, 0, 2, accent);
      case 8: // Peaks
        dot(17, -18, 11, spark);
        _peak(canvas, -14, 34, accent);
        _peak(canvas, 16, 26, main);
      case 9: // Diamonds
        for (final (x, y, paint) in [
          (0.0, -19.0, main),
          (19.0, 0.0, spark),
          (0.0, 19.0, main),
          (-19.0, 0.0, accent),
        ]) {
          canvas
            ..save()
            ..translate(x, y)
            ..rotate(pi / 4);
          canvas
            ..drawRRect(
              RRect.fromLTRBR(-12, -12, 12, 12, const Radius.circular(4)),
              paint,
            )
            ..restore();
        }
      case 10: // Flower
        for (var i = 0; i < 6; i++) {
          turned(i / 6, () => dot(0, -21, 13, i.isEven ? main : accent));
        }
        dot(0, 0, 13, spark);
      case 11: // Waves
        for (final (row, paint) in [main, accent, spark].indexed) {
          for (var i = -2; i <= 2; i++) {
            wedge(
              i * 26.0 + (row.isOdd ? 13 : 0),
              row * 22.0 - 22,
              13,
              0,
              2,
              paint,
            );
          }
        }
      case 12: // Orbit
        ring(29, 6, main);
        // Never green on the rim, where it would pass for the online dot.
        final isSun = design.palette == 2;
        dot(0, 0, 14, isSun ? accent : spark);
        dot(20.5, -20.5, 9, isSun ? main : accent);
      case 13: // Turning squares
        for (final (i, paint) in [main, spark, accent].indexed) {
          final half = 31.0 - i * 10;
          turned(i / 12, () {
            canvas.drawRRect(
              RRect.fromLTRBR(
                -half,
                -half,
                half,
                half,
                Radius.circular(half / 2.6),
              ),
              paint,
            );
          });
        }
      case 14: // Spark
        for (var i = 0; i < 4; i++) {
          turned(i / 8, () => pill(0, 0, 13, 74, i.isEven ? main : accent));
        }
        dot(0, 0, 13, spark);
      case 15: // Building blocks
        wedge(-28, 0, 28, 3, 1, main);
        dot(14, -14, 14, spark);
        canvas.drawRRect(
          RRect.fromLTRBR(-28, 0, 0, 28, const Radius.circular(8)),
          accent,
        );
        wedge(0, 0, 28, 0, 1, main);
    }
  }

  /// A leaf from the centre up and to the right.
  static void _petal(Canvas canvas, double size, Paint paint) =>
      canvas.drawPath(
        Path()
          ..moveTo(1, -1)
          ..arcToPoint(Offset(size, -size), radius: Radius.circular(size))
          ..arcToPoint(const Offset(1, -1), radius: Radius.circular(size)),
        paint,
      );

  static void _peak(Canvas canvas, double x, double half, Paint paint) =>
      canvas.drawPath(
        Path()
          ..moveTo(x - half, 50)
          ..lineTo(x - 4, 34 - half * 1.05)
          ..quadraticBezierTo(x, 30 - half * 1.05, x + 4, 34 - half * 1.05)
          ..lineTo(x + half, 50)
          ..close(),
        paint,
      );

  @override
  bool shouldRepaint(_AvatarPainter old) => old.design != design;
}
