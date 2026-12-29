import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// A full-width primary button that shows progress while [onPressed] runs.
class BusyButton extends StatelessWidget {
  const BusyButton({
    super.key,
    required this.label,
    required this.isBusy,
    required this.onPressed,
  });

  final String label;
  final bool isBusy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: isBusy ? null : onPressed,
        child: AnimatedSwitcher(
          duration: Motion.of(context, Motion.quick),
          child: isBusy
              ? const SizedBox.square(
                  key: ValueKey('busy'),
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    semanticsLabel: 'Working',
                  ),
                )
              : Text(label, key: ValueKey(label)),
        ),
      ),
    );
  }
}
