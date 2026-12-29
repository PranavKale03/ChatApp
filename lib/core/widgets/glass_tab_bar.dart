import 'dart:ui';

import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/select_turn.dart';
import 'package:material_ui/material_ui.dart';

class GlassTab {
  const GlassTab({
    required this.icon,
    required this.label,
    this.badge = 0,
    this.turns = 0.04,
  });

  final IconData icon;
  final String label;
  final int badge;

  /// How far the icon turns when selected. A gear suits more than a person.
  final double turns;
}

/// An iPhone-style tab bar: frosted glass floating over the content, with a
/// highlight that slides to the open tab, or follows a finger across the bar.
class GlassTabBar extends StatefulWidget {
  const GlassTabBar({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
    required this.action,
  });

  final List<GlassTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;

  /// The round button beside the bar.
  final Widget action;

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

class _GlassTabBarState extends State<GlassTabBar>
    with SingleTickerProviderStateMixin {
  static const _height = 64.0;
  static const _inset = 4.0;
  static const _spring = SpringDescription(
    mass: 1,
    stiffness: 380,
    damping: 30,
  );

  /// Where the highlight is, measured in tabs.
  late final _position = AnimationController.unbounded(
    vsync: this,
    value: widget.selected.toDouble(),
  );

  /// The tab under the finger while dragging, otherwise null.
  int? _dragged;

  @override
  void didUpdateWidget(GlassTabBar old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected && _dragged == null) _settle();
  }

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  void _settle() {
    final target = widget.selected.toDouble();
    if (MediaQuery.disableAnimationsOf(context)) {
      _position.value = target;
    } else {
      _position.animateWith(
        SpringSimulation(_spring, _position.value, target, _position.velocity),
      );
    }
  }

  void _select(int index) {
    if (index == widget.selected) return;
    HapticFeedback.selectionClick();
    widget.onSelected(index);
  }

  void _drag(double x, double tabWidth) {
    _position.value = (x / tabWidth - 0.5).clamp(0, widget.tabs.length - 1.0);
    final under = _position.value.round();
    if (under == _dragged) return;
    if (_dragged != null) HapticFeedback.selectionClick();
    setState(() => _dragged = under);
  }

  void _drop() {
    // A plain tap also cancels the drag, before one has started.
    final dropped = _dragged;
    if (dropped == null) return;
    setState(() => _dragged = null);
    dropped == widget.selected ? _settle() : widget.onSelected(dropped);
  }

  @override
  Widget build(BuildContext context) {
    final surface = context.colors.surface;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Fades the list out, so no scraps of text show around the glass.
        Positioned.fill(
          top: -Space.xl,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    surface.withValues(alpha: 0),
                    surface.withValues(alpha: 0.85),
                    surface,
                  ],
                  stops: const [0, 0.55, 1],
                ),
              ),
            ),
          ),
        ),
        _buildBar(context),
      ],
    );
  }

  Widget _buildBar(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: Space.lg),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Row(
              children: [
                Expanded(child: _buildGlass(context)),
                const SizedBox(width: Space.md),
                SizedBox.square(dimension: _height, child: widget.action),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGlass(BuildContext context) {
    final colors = context.colors;
    final isDark = colors.brightness == Brightness.dark;
    const shape = StadiumBorder();
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: shape,
        shadows: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.6 : 0.16),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: shape),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color:
                  (isDark
                          ? colors.surfaceContainerHigh
                          : colors.surfaceContainerLowest)
                      .withValues(alpha: 0.74),
              // The lit rim that makes it read as glass.
              shape: StadiumBorder(
                side: BorderSide(
                  color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.9),
                ),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(_inset),
              child: SizedBox(
                height: _height - _inset * 2,
                // The height is fixed, so text can only grow so far.
                child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.3,
                  child: LayoutBuilder(
                    builder: (context, constraints) =>
                        _buildTabs(constraints.maxWidth / widget.tabs.length),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(double tabWidth) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) =>
          _drag(details.localPosition.dx, tabWidth),
      onHorizontalDragEnd: (_) => _drop(),
      onHorizontalDragCancel: _drop,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          AnimatedBuilder(
            animation: _position,
            builder: (context, child) {
              // Stretches with speed, like a drop being pulled along.
              final stretch = (_position.velocity.abs() * 1.6).clamp(0, 18);
              return Positioned(
                left: _position.value * tabWidth - stretch / 2,
                width: tabWidth + stretch,
                top: stretch / 9,
                bottom: stretch / 9,
                child: child!,
              );
            },
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: context.colors.primaryContainer,
                shape: const StadiumBorder(),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, tab) in widget.tabs.indexed)
                Expanded(
                  child: _Tab(
                    tab: tab,
                    isSelected: index == widget.selected,
                    isLit: index == (_dragged ?? widget.selected),
                    onTap: () => _select(index),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.tab,
    required this.isSelected,
    required this.isLit,
    required this.onTap,
  });

  final GlassTab tab;
  final bool isSelected;

  /// Under the highlight. Differs from [isSelected] only during a drag.
  final bool isLit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isLit
        ? context.colors.onPrimaryContainer
        : context.colors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      label: tab.badge > 0 ? '${tab.label}, ${tab.badge} unread' : tab.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge.count(
              count: tab.badge,
              isLabelVisible: tab.badge > 0,
              offset: const Offset(10, -5),
              child: SelectTurn(
                isSelected: isLit,
                turns: tab.turns,
                child: Icon(tab.icon, size: 22, color: color),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              tab.label,
              maxLines: 1,
              style: context.text.labelSmall?.copyWith(
                color: color,
                fontWeight: isLit ? FontWeight.w700 : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
