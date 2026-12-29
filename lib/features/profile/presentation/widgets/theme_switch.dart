import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/select_turn.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Switches the whole app between light and dark, or follows the phone.
class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({super.key});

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
      builder: (context, mode, _) {
        final selected = _options.indexWhere((option) => option.$1 == mode);
        return Material(
          color: context.colors.surfaceContainerHigh,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(Space.xs),
            child: SizedBox(
              height: 48,
              child: Stack(
                children: [
                  AnimatedAlign(
                    duration: Motion.of(context, Motion.standard),
                    curve: Motion.curve,
                    alignment: Alignment(selected - 1, 0),
                    child: FractionallySizedBox(
                      widthFactor: 1 / _options.length,
                      heightFactor: 1,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: context.colors.primary,
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, (value, icon, label))
                          in _options.indexed)
                        Expanded(
                          child: _Option(
                            icon: icon,
                            label: label,
                            isSelected: index == selected,
                            onTap: () => preference.choose(value),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? context.colors.onPrimary
        : context.colors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SelectTurn(
              isSelected: isSelected,
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              // Three options share one row, so they can only grow so far.
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.3),
              style: context.text.labelMedium?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
