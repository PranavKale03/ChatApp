import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The Kinline mark: two people meeting along one line, forming a K.
class AppLogo extends StatefulWidget {
  const AppLogo({
    super.key,
    this.size = 64,
    this.animate = false,
    this.onPlum = false,
  });

  final double size;

  /// Draws the line, then unfolds the two halves from where they meet it.
  /// A tap plays it again.
  final bool animate;

  /// For the plum band and launch screen, where a plum line would vanish.
  final bool onPlum;

  @override
  State<AppLogo> createState() => _AppLogoState();
}

class _AppLogoState extends State<AppLogo> with SingleTickerProviderStateMixin {
  late final _assembly = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: widget.animate ? 0 : 1,
  );
  bool _hasPlayed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.animate && !_hasPlayed) _play();
    _hasPlayed = true;
  }

  void _play() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _assembly.value = 1;
    } else {
      _assembly.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _assembly.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLight =
        widget.onPlum || Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      label: 'Kinline',
      image: true,
      child: GestureDetector(
        excludeFromSemantics: true,
        onTap: widget.animate ? _play : null,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _LogoPainter(
            line: isLight ? Colors.white : AppColors.plum,
            assembly: _assembly,
          ),
        ),
      ),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.line, required this.assembly})
    : super(repaint: assembly);

  final Color line;
  final Animation<double> assembly;

  // Drawn on a 64-unit square. assets/brand/logo.svg holds the same shapes.
  static final _line = RRect.fromLTRBR(
    2,
    0,
    19,
    64,
    const Radius.circular(8.5), //
  );
  static final _upper = Path()
    ..moveTo(25, 29)
    ..lineTo(25, 16)
    ..arcToPoint(const Offset(41, 0), radius: const Radius.circular(16))
    ..lineTo(54, 0)
    ..arcToPoint(const Offset(62, 8), radius: const Radius.circular(8))
    ..arcToPoint(const Offset(41, 29), radius: const Radius.circular(21))
    ..close();
  static final _lower = _upper.transform(
    (Matrix4.identity()
          ..translateByDouble(0, 64, 0, 1)
          ..scaleByDouble(1, -1, 1, 1))
        .storage,
  );

  static const _lineStage = Interval(0, 0.5, curve: Motion.curve);
  static const _upperStage = Interval(0.2, 0.85, curve: Motion.curve);
  static const _lowerStage = Interval(0.35, 1, curve: Motion.curve);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64);
    final grown = _lineStage.transform(assembly.value);
    canvas
      ..save()
      ..translate(0, 32)
      ..scale(1, grown)
      ..translate(0, -32)
      ..drawRRect(_line, Paint()..color = line)
      ..restore();
    _unfold(
      canvas,
      _upper,
      const Offset(25, 29),
      AppColors.coral,
      _upperStage,
      1,
    );
    _unfold(
      canvas,
      _lower,
      const Offset(25, 35),
      AppColors.sun,
      _lowerStage,
      -1,
    );
  }

  /// Opens [half] from [hinge], the corner where it meets the line.
  void _unfold(
    Canvas canvas,
    Path half,
    Offset hinge,
    Color color,
    Interval stage,
    int direction,
  ) {
    final open = stage.transform(assembly.value);
    if (open == 0) return;
    canvas
      ..save()
      ..translate(hinge.dx, hinge.dy)
      ..rotate((1 - open) * 0.9 * direction)
      ..scale(open)
      ..translate(-hinge.dx, -hinge.dy)
      ..drawPath(half, Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.line != line;
}
