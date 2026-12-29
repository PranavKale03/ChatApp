import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/glass.dart';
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
        // Quiets the list below the bar. Behind the glass it stays visible.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    surface.withValues(alpha: 0),
                    surface.withValues(alpha: 0.96),
                  ],
                  stops: const [0.35, 0.8],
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
    return Glass(
      radius: _height / 2,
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
                color: context.colors.onSurface.withValues(
                  alpha: context.colors.brightness == Brightness.dark
                      ? 0.14
                      : 0.07,
                ),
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
        : context.colors.onSurface;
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
