import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/select_turn.dart';
import 'package:material_ui/material_ui.dart';

class FloatingNavDestination {
  const FloatingNavDestination({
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

/// Material's navigation bar in a floating pill, beside one round action.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.destinations,
    required this.selected,
    required this.onSelected,
    required this.action,
  });

  static const _height = 68.0;

  final List<FloatingNavDestination> destinations;
  final int selected;
  final ValueChanged<int> onSelected;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: Space.lg),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: NavigationBarTheme.of(context).backgroundColor,
                    shadowColor: colors.shadow.withValues(alpha: 0.4),
                    elevation: 6,
                    shape: StadiumBorder(
                      side: BorderSide(color: colors.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: MediaQuery.removePadding(
                      context: context,
                      removeBottom: true,
                      child: NavigationBar(
                        height: _height,
                        selectedIndex: selected,
                        onDestinationSelected: onSelected,
                        animationDuration: Motion.of(context, Motion.standard),
                        destinations: [
                          for (final (index, item) in destinations.indexed)
                            NavigationDestination(
                              label: item.label,
                              icon: Badge.count(
                                count: item.badge,
                                isLabelVisible: item.badge > 0,
                                offset: const Offset(10, -5),
                                child: SelectTurn(
                                  isSelected: index == selected,
                                  turns: item.turns,
                                  child: Icon(item.icon),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: Space.md),
                SizedBox.square(dimension: _height, child: action),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
