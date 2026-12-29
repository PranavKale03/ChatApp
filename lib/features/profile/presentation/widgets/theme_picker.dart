import 'package:flutter/services.dart';
import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/select_turn.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Light, dark, or whatever the phone uses, each shown as a tiny chat.
class ThemePicker extends StatelessWidget {
  const ThemePicker({super.key, this.wallpaper = 0});

  /// The chosen chat background, so the previews match real chats.
  final int wallpaper;

  static const _options = [
    (ThemeMode.light, LucideIcons.sun, 'Light'),
    (ThemeMode.dark, LucideIcons.moon, 'Dark'),
    (ThemeMode.system, LucideIcons.smartphone, 'Auto'),
  ];

  @override
  Widget build(BuildContext context) {
    final preference = context.themePreference;
    return ValueListenableBuilder(
      valueListenable: preference,
      builder: (context, selected, _) => Row(
        spacing: Space.md,
        children: [
          for (final (mode, icon, label) in _options)
            Expanded(
              child: _Option(
                mode: mode,
                icon: icon,
                label: label,
                wallpaper: wallpaper,
                isSelected: mode == selected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  preference.choose(mode);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.mode,
    required this.icon,
    required this.label,
    required this.wallpaper,
    required this.isSelected,
    required this.onTap,
  });

  final ThemeMode mode;
  final IconData icon;
  final String label;
  final int wallpaper;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = isSelected ? colors.primary : colors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corner.bubble),
        child: Column(
          children: [
            AnimatedContainer(
              duration: Motion.of(context, Motion.standard),
              curve: Motion.curve,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Corner.bubble),
                border: Border.all(
                  width: 2.5,
                  color: isSelected
                      ? colors.primary
                      : colors.primary.withValues(alpha: 0),
                ),
              ),
              child: AspectRatio(
                aspectRatio: 0.86,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_previewCorner),
                    border: Border.all(color: colors.outlineVariant),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(_previewCorner),
                    child: CustomPaint(painter: _TinyChat(mode, wallpaper)),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.xs),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SelectTurn(
                    isSelected: isSelected,
                    child: Icon(icon, size: 18, color: ink),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    // Three options share one row, so they can only grow so far.
                    textScaler: MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3),
                    style: context.text.labelMedium?.copyWith(
                      color: ink,
                      fontWeight: isSelected ? FontWeight.w700 : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The ring's corner less its width and gap, so the curves run parallel.
  static const _previewCorner = Corner.bubble - 5.5;
}

/// A chat in miniature, 100 units wide, in a theme's real colours.
class _TinyChat extends CustomPainter {
  const _TinyChat(this.mode, this.wallpaper);

  final ThemeMode mode;
  final int wallpaper;

  @override
  void paint(Canvas canvas, Size size) {
    final height = size.height / size.width * 100;
    canvas.scale(size.width / 100);
    _drawChat(
      canvas,
      height,
      mode == ThemeMode.dark ? ChatColors.dark : ChatColors.light,
    );
    if (mode == ThemeMode.system) {
      // Auto is both, meeting on a slant.
      canvas.clipPath(
        Path()..addPolygon([
          const Offset(66, 0),
          const Offset(100, 0),
          Offset(100, height),
          Offset(34, height),
        ], true),
      );
      _drawChat(canvas, height, ChatColors.dark);
    }
  }

  void _drawChat(Canvas canvas, double height, ChatColors chat) {
    void pill(double x, double y, double width, double height, Color color) =>
        canvas.drawRRect(
          RRect.fromLTRBR(
            x,
            y,
            x + width,
            y + height,
            Radius.circular(height / 2),
          ),
          Paint()..color = color,
        );

    canvas
      ..drawRect(
        Rect.fromLTWH(0, 0, 100, height),
        Paint()..color = chat.wallpapers[wallpaper],
      )
      ..drawRect(const Rect.fromLTWH(0, 0, 100, 27), Paint()..color = chat.band)
      ..drawCircle(
        const Offset(18, 13.5),
        6.5,
        Paint()..color = AppColors.coral,
      );
    pill(30, 11, 34, 5, chat.onBand.withValues(alpha: 0.75));
    pill(9, 38, 52, 15, chat.theirs);
    pill(43, 59, 48, 15, chat.mine);
    pill(9, 80, 38, 15, chat.theirs);
  }

  @override
  bool shouldRepaint(_TinyChat old) =>
      old.mode != mode || old.wallpaper != wallpaper;
}
