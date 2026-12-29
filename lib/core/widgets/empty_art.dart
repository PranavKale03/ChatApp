import 'dart:math';

import 'package:kinline/core/avatar/avatar_art.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// The small scenes in empty screens, built from the avatars' shapes.
///
/// Each one assembles, moves gently for a few breaths, then rests. A tap plays
/// it again.
class EmptyArt extends StatefulWidget {
  /// Two people about to talk.
  const EmptyArt.chats({super.key}) : _scene = _chats, _person = null;

  /// Faces gathering around a free place.
  const EmptyArt.people({super.key}) : _scene = _people, _person = null;

  /// Everything read.
  const EmptyArt.caughtUp({super.key}) : _scene = _caughtUp, _person = null;

  /// Everyone away for the night.
  const EmptyArt.asleep({super.key}) : _scene = _asleep, _person = null;

  /// A lens passing over the wrong faces.
  const EmptyArt.noMatch({super.key}) : _scene = _noMatch, _person = null;

  /// A shield with nothing to hold back.
  const EmptyArt.safe({super.key}) : _scene = _safe, _person = null;

  /// A line that doesn't reach the other side.
  const EmptyArt.disconnected({super.key})
    : _scene = _disconnected,
      _person = null;

  /// A wave to [person].
  const EmptyArt.hello(UserProfile person, {super.key})
    : _scene = _hello,
      _person = person;

  final List<Widget> Function(BuildContext, _Beat, UserProfile?) _scene;
  final UserProfile? _person;

  @override
  State<EmptyArt> createState() => _EmptyArtState();
}

const _stage = Size(260, 190);
const _middle = Offset(130, 100);

class _EmptyArtState extends State<EmptyArt> with TickerProviderStateMixin {
  late final _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );
  late final _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3400),
  );
  late final _moving = Listenable.merge([_entrance, _breath]);
  bool _hasPlayed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasPlayed) _play();
    _hasPlayed = true;
  }

  void _play() {
    _breath.value = 0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
      return;
    }
    _entrance.forward(from: 0).then((_) {
      // Rests in the end, so a forgotten screen doesn't drain the battery.
      if (mounted) _breath.repeat(count: 5);
    });
  }

  @override
  void dispose() {
    _entrance.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: GestureDetector(
        onTap: _play,
        child: RepaintBoundary(
          child: SizedBox.fromSize(
            size: _stage,
            child: AnimatedBuilder(
              animation: _moving,
              builder: (context, _) => Stack(
                clipBehavior: Clip.none,
                children: widget._scene(
                  context,
                  _Beat(_entrance.value, _breath.value),
                  widget._person,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Where a scene is in its entrance, and in the breath after it.
class _Beat {
  const _Beat(this._entrance, this._breath);

  final double _entrance;
  final double _breath;

  /// 0 before [start], 1 from [end], eased between.
  double at(double start, double end) =>
      Interval(start, end, curve: Motion.curve).transform(_entrance);

  /// From -1 to 1 and back to rest. [lag] offsets one shape from another.
  double sway([double lag = 0]) => _breath == 0 || _breath == 1
      ? 0
      : sin((_breath * 2 - lag) * 2 * pi) *
            // Eases in and out of rest.
            sin(_breath * pi);
}

/// Places [child] around [center], growing from nothing as [shown] nears 1.
Widget _put(
  Offset center,
  double size,
  Widget child, {
  double shown = 1,
  double turn = 0,
  double? height,
}) {
  final tall = height ?? size;
  return Positioned(
    left: center.dx - size / 2,
    top: center.dy - tall / 2,
    width: size,
    height: tall,
    child: Transform.rotate(
      angle: turn,
      child: Transform.scale(scale: shown, child: child),
    ),
  );
}

Widget _ground(_Beat beat, Color color) => _put(
  _middle,
  164,
  DecoratedBox(
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  ),
  shown: beat.at(0, 0.45),
);

/// An avatar with an edge in the page's colour, so it stands off the ground.
Widget _face(BuildContext context, AvatarDesign design) => DecoratedBox(
  decoration: BoxDecoration(
    color: context.colors.surface,
    shape: BoxShape.circle,
  ),
  child: Padding(padding: const EdgeInsets.all(4), child: AvatarArt(design)),
);

/// A bubble whose sharper corner points at its sender.
Widget _bubble(Color color, {required bool isMine, required Widget child}) =>
    DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(Corner.bubble),
          topRight: const Radius.circular(Corner.bubble),
          bottomLeft: Radius.circular(isMine ? Corner.bubble : 6),
          bottomRight: Radius.circular(isMine ? 6 : Corner.bubble),
        ),
      ),
      child: Center(child: child),
    );

Widget _typing(_Beat beat, Color color, double lag) => Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 6,
  children: [
    for (var i = 0; i < 3; i++)
      Transform.translate(
        offset: Offset(0, 4 * beat.sway(lag + i * 0.14)),
        child: CircleAvatar(radius: 4.5, backgroundColor: color),
      ),
  ],
);

List<Widget> _chats(BuildContext context, _Beat beat, _) {
  final chat = context.chatColors;
  final left = beat.at(0.15, 0.6);
  final right = beat.at(0.25, 0.7);
  return [
    _ground(beat, chat.coral.fill),
    _put(
      Offset(-10 + 64 * left, 138),
      76,
      _face(context, const AvatarDesign(5, 1)),
      turn: -0.8 * (1 - left),
    ),
    _put(
      Offset(270 - 64 * right, 138),
      76,
      _face(context, const AvatarDesign(10, 4)),
      turn: 0.8 * (1 - right),
    ),
    _put(
      Offset(96, 70 + 3 * beat.sway()),
      92,
      height: 50,
      shown: beat.at(0.5, 0.85),
      _bubble(
        AppColors.sun,
        isMine: false,
        child: _typing(beat, AppColors.plum, 0),
      ),
    ),
    _put(
      Offset(178, 34 + 3 * beat.sway(0.3)),
      92,
      height: 50,
      shown: beat.at(0.65, 1),
      _bubble(chat.mine, isMine: true, child: _typing(beat, chat.onMine, 0.5)),
    ),
  ];
}

List<Widget> _people(BuildContext context, _Beat beat, _) {
  const faces = [
    AvatarDesign(14, 4),
    AvatarDesign(6, 0),
    AvatarDesign(4, 3),
    AvatarDesign(1, 1),
    AvatarDesign(3, 0),
    AvatarDesign(12, 3),
  ];
  final open = beat.at(0.2, 0.9);
  return [
    _ground(beat, context.chatColors.sun.fill),
    for (final (index, design) in faces.indexed)
      _put(
        _middle +
            Offset.fromDirection(
              // Unwinds a third of a turn on the way out.
              2 * pi * (index / faces.length - (1 - open) / 3) +
                  0.1 * beat.sway(),
              1,
            ).scale(102 * open, 74 * open),
        54,
        _face(context, design),
        shown: open,
      ),
    _put(
      _middle,
      80,
      shown: beat.at(0.45, 0.95) * (1 + 0.04 * beat.sway(0.25)),
      CircleAvatar(
        backgroundColor: context.chatColors.mine,
        child: Icon(
          LucideIcons.userRoundPlus,
          size: 34,
          color: context.chatColors.onMine,
        ),
      ),
    ),
  ];
}

List<Widget> _caughtUp(BuildContext context, _Beat beat, _) {
  final chat = context.chatColors;
  const colors = [
    AppColors.coral,
    AppColors.sun,
    Color(0xFF7A55C7),
    Color(0xFF3C9BD9),
  ];
  final burst = beat.at(0.45, 1);
  return [
    _ground(beat, chat.mint.fill),
    for (var i = 0; i < 10; i++)
      _put(
        _middle +
            Offset.fromDirection(2 * pi * i / 10 + 0.3, 1).scale(
              (96 + i % 3 * 12) * burst,
              (72 + i % 2 * 14 + 3 * beat.sway(i / 10)) * burst,
            ),
        i.isEven ? 12 : 10,
        height: i % 3 == 0 ? 22 : null,
        turn: i * 0.9 + burst * 2,
        shown: burst,
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors[i % colors.length],
            borderRadius: BorderRadius.circular(i % 3 == 1 ? 3 : 8),
          ),
        ),
      ),
    _put(
      _middle + Offset(0, 3 * beat.sway()),
      112,
      height: 82,
      shown: beat.at(0.15, 0.6),
      _bubble(
        chat.mine,
        isMine: true,
        child: CustomPaint(
          size: const Size(52, 34),
          painter: _TickPainter(
            chat.onMine,
            beat.at(0.5, 0.95),
            isDouble: true,
          ),
        ),
      ),
    ),
  ];
}

List<Widget> _asleep(BuildContext context, _Beat beat, _) {
  final lilac = context.chatColors.lilac;
  final rise = beat.at(0.2, 0.85);
  return [
    _ground(beat, lilac.fill),
    for (final (index, (x, y, size)) in const [
      (72.0, 60.0, 9.0),
      (104.0, 40.0, 6.0),
      (196.0, 88.0, 7.0),
      (214.0, 48.0, 10.0),
      (44.0, 92.0, 6.0),
    ].indexed)
      _put(
        Offset(x, y),
        size,
        shown:
            beat.at(0.5 + index * 0.06, 0.8 + index * 0.05) *
            (1 + 0.35 * beat.sway(index * 0.2)),
        CircleAvatar(backgroundColor: lilac.ink),
      ),
    _put(
      Offset(158, 120 - 64 * rise),
      62,
      turn: -0.6 * (1 - rise) + 0.08 * beat.sway(),
      shown: rise,
      const CustomPaint(painter: _MoonPainter()),
    ),
    for (final (index, (x, design)) in const [
      (92.0, AvatarDesign(12, 4)),
      (156.0, AvatarDesign(4, 1)),
    ].indexed)
      _put(
        Offset(x, 136 + 2.5 * beat.sway(index * 0.25)),
        74,
        shown: beat.at(0.1 + index * 0.1, 0.6 + index * 0.1),
        turn: index == 0 ? 0.2 : -0.12,
        Stack(
          fit: StackFit.expand,
          children: [
            _face(context, design),
            Align(
              alignment: const Alignment(0.86, 0.86),
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: context.colors.outline,
                  shape: BoxShape.circle,
                  border: Border.all(color: context.colors.surface, width: 3),
                ),
              ),
            ),
          ],
        ),
      ),
  ];
}

List<Widget> _noMatch(BuildContext context, _Beat beat, _) {
  // Passes over everyone, then settles in the middle.
  final lens = 40 + 90 * beat.at(0.2, 1) + 62 * beat.sway();
  return [
    _ground(beat, context.chatColors.sun.fill),
    for (final (index, design) in const [
      AvatarDesign(6, 4),
      AvatarDesign(9, 1),
      AvatarDesign(7, 0),
    ].indexed)
      _put(
        Offset(52 + index * 78, 100),
        62,
        shown:
            beat.at(index * 0.1, 0.45 + index * 0.1) *
            // Grows as the lens passes.
            (1 + 0.28 * max(0, 1 - (lens - 52 - index * 78).abs() / 60)),
        _face(context, design),
      ),
    _put(
      Offset(lens + 12, 112),
      124,
      shown: beat.at(0.1, 0.5),
      CustomPaint(painter: _LensPainter(context.colors.onSurface)),
    ),
  ];
}

List<Widget> _safe(BuildContext context, _Beat beat, _) {
  final lilac = context.chatColors.lilac;
  final out = beat.at(0.3, 0.85);
  return [
    _ground(beat, lilac.fill),
    for (final (side, design) in const [
      (-1, AvatarDesign(10, 0)),
      (1, AvatarDesign(5, 3)),
    ])
      _put(
        _middle + Offset(side * (78 * out + 2 * beat.sway()), 18),
        70,
        turn: side * (0.9 * (1 - out) - 0.06 * beat.sway()),
        shown: out,
        _face(context, design),
      ),
    _put(
      _middle + Offset(0, -2 + 3 * beat.sway(0.2)),
      96,
      height: 114,
      shown: beat.at(0.1, 0.6),
      CustomPaint(
        painter: _ShieldPainter(color: lilac.ink, edge: context.colors.surface),
        child: Center(
          child: CustomPaint(
            size: const Size(40, 32),
            painter: _TickPainter(lilac.fill, beat.at(0.55, 1)),
          ),
        ),
      ),
    ),
  ];
}

List<Widget> _disconnected(BuildContext context, _Beat beat, _) {
  final coral = context.chatColors.coral;
  final reach = beat.at(0.3, 0.8);
  return [
    _ground(beat, coral.fill),
    for (final side in const [-1, 1])
      for (var i = 0; i < 3; i++)
        _put(
          _middle + Offset(side * (72.0 - i * 15), 0),
          9,
          shown: ((reach * 3) - i).clamp(0, 1).toDouble(),
          CircleAvatar(backgroundColor: coral.ink),
        ),
    for (final (side, design) in const [
      (-1, AvatarDesign(2, 4)),
      (1, AvatarDesign(14, 1)),
    ])
      _put(
        _middle + Offset(side * (100 + 3 * beat.sway()), 0),
        68,
        shown: beat.at(0.1, 0.55),
        _face(context, design),
      ),
    _put(
      _middle,
      56,
      shown: beat.at(0.55, 1),
      turn: 0.16 * beat.sway(0.1),
      CircleAvatar(
        backgroundColor: context.colors.surface,
        child: Icon(LucideIcons.unplug, size: 26, color: coral.ink),
      ),
    ),
  ];
}

List<Widget> _hello(BuildContext context, _Beat beat, UserProfile? person) {
  final chat = context.chatColors;
  final wave = beat.at(0.5, 0.9);
  return [
    _ground(beat, chat.lilac.fill),
    _put(
      _middle + const Offset(-12, 10),
      112,
      shown: beat.at(0.1, 0.6),
      DecoratedBox(
        decoration: BoxDecoration(
          color: context.colors.surface,
          shape: BoxShape.circle,
        ),
        child: Center(child: PersonAvatar(person: person!, size: 102)),
      ),
    ),
    _put(
      _middle + Offset(66, -48 + 3 * beat.sway()),
      74,
      height: 58,
      shown: wave,
      _bubble(
        chat.mine,
        isMine: false,
        child: Transform.rotate(
          angle: 0.35 * (1 - wave) + 0.3 * beat.sway(0.1),
          child: Icon(LucideIcons.hand, size: 28, color: chat.onMine),
        ),
      ),
    ),
  ];
}

/// One tick or two, drawn as far as [progress].
class _TickPainter extends CustomPainter {
  const _TickPainter(this.color, this.progress, {this.isDouble = false});

  final Color color;
  final double progress;
  final bool isDouble;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final width = isDouble ? size.width * 0.72 : size.width;
    final tick = Path()
      ..moveTo(0, size.height * 0.52)
      ..lineTo(width * 0.36, size.height)
      ..lineTo(width, 0);
    final second = Path()
      ..moveTo(size.width * 0.58, size.height)
      ..lineTo(size.width * 1.16, 0);
    for (final (index, path) in [tick, if (isDouble) second].indexed) {
      final line = path.computeMetrics().single;
      final drawn = isDouble
          ? (progress * 2 - index).clamp(0.0, 1.0)
          : progress;
      if (drawn > 0) {
        canvas.drawPath(line.extractPath(0, line.length * drawn), pen);
      }
    }
  }

  @override
  bool shouldRepaint(_TickPainter old) =>
      old.progress != progress || old.color != color;
}

class _ShieldPainter extends CustomPainter {
  const _ShieldPainter({required this.color, required this.edge});

  final Color color;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(:width, :height) = size;
    final shield = Path()
      ..moveTo(width * 0.5, 0)
      ..quadraticBezierTo(
        width * 0.72,
        height * 0.14,
        width * 0.92,
        height * 0.14,
      )
      ..quadraticBezierTo(width, height * 0.14, width, height * 0.24)
      ..lineTo(width, height * 0.5)
      ..cubicTo(
        width,
        height * 0.76,
        width * 0.76,
        height * 0.92,
        width * 0.5,
        height,
      )
      ..cubicTo(width * 0.24, height * 0.92, 0, height * 0.76, 0, height * 0.5)
      ..lineTo(0, height * 0.24)
      ..quadraticBezierTo(0, height * 0.14, width * 0.08, height * 0.14)
      ..quadraticBezierTo(width * 0.28, height * 0.14, width * 0.5, 0)
      ..close();
    canvas
      ..drawPath(
        shield,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 10,
      )
      ..drawPath(shield, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ShieldPainter old) =>
      old.color != color || old.edge != edge;
}

class _MoonPainter extends CustomPainter {
  const _MoonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.width / 2;
    final center = size.center(Offset.zero);
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
        Path()..addOval(
          Rect.fromCircle(
            center: center.translate(radius * 0.55, -radius * 0.3),
            radius: radius * 0.82,
          ),
        ),
      ),
      Paint()..color = AppColors.sun,
    );
  }

  @override
  bool shouldRepaint(_MoonPainter old) => false;
}

class _LensPainter extends CustomPainter {
  const _LensPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8;
    canvas
      ..drawCircle(const Offset(50, 50), 44, pen)
      ..drawLine(
        const Offset(88, 88),
        const Offset(110, 110),
        pen..strokeWidth = 14,
      );
  }

  @override
  bool shouldRepaint(_LensPainter old) => old.color != color;
}
