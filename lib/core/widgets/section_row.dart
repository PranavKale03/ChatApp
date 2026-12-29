import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// A row in a [SectionCard] that opens or does something.
class SectionRow extends StatelessWidget {
  const SectionRow({
    super.key,
    required this.icon,
    required this.tint,
    required this.label,
    required this.onTap,
    this.value,
    this.isCareful = false,
    this.opens = true,
  });

  final IconData icon;
  final Tint tint;
  final String label;
  final VoidCallback onTap;

  /// What is chosen now.
  final String? value;

  /// Marks an action that needs care.
  final bool isCareful;

  /// Whether it leads somewhere, shown by an arrow.
  final bool opens;

  @override
  Widget build(BuildContext context) {
    final quiet = context.colors.onSurfaceVariant;
    return ListTile(
      minTileHeight: 64,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: IconDot(icon, tint),
      title: Text(
        label,
        style: context.text.titleMedium?.copyWith(
          color: isCareful ? context.colors.error : null,
        ),
      ),
      trailing: isCareful || !opens
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.xs,
              children: [
                if (value case final value?)
                  Text(
                    value,
                    style: context.text.bodyMedium?.copyWith(color: quiet),
                  ),
                Icon(LucideIcons.chevronRight, size: 20, color: quiet),
              ],
            ),
      onTap: onTap,
    );
  }
}
