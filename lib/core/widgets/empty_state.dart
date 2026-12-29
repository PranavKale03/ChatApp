import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/empty_art.dart';
import 'package:kinline/core/widgets/settle_in.dart';
import 'package:material_ui/material_ui.dart';

/// Explains why a space is empty and what to do next.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    required this.body,
    required this.art,
    this.action,
  });

  final String title;
  final String body;
  final EmptyArt art;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) =>
          // The words matter more than the picture when the keyboard is open.
          _build(context, (box.maxHeight - 260).clamp(90.0, 190.0)),
    );
  }

  Widget _build(BuildContext context, double artHeight) {
    final isTight = artHeight < 150;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: Space.xxl,
          vertical: isTight ? Space.md : Space.xxl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: artHeight,
                child: FittedBox(child: art),
              ),
              SizedBox(height: isTight ? Space.md : Space.xl),
              SettleIn(
                index: 4,
                animates: true,
                child: Text(
                  title,
                  style: context.text.headlineMedium,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: Space.sm),
              SettleIn(
                index: 6,
                animates: true,
                child: Text(
                  body,
                  style: context.text.bodyLarge?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (action case final action?) ...[
                SizedBox(height: isTight ? Space.sm : Space.xl),
                SettleIn(index: 8, animates: true, child: action),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
