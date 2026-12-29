import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

class EmojiPanel extends StatelessWidget {
  const EmojiPanel({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return EmojiPicker(
      textEditingController: controller,
      config: Config(
        height: 280,
        emojiViewConfig: EmojiViewConfig(
          columns: 8,
          emojiSizeMax: 28,
          backgroundColor: Colors.transparent,
          noRecents: Text(
            'Emoji you use will show up here',
            style: context.text.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        categoryViewConfig: CategoryViewConfig(
          initCategory: Category.SMILEYS,
          backgroundColor: Colors.transparent,
          indicatorColor: colors.primary,
          iconColor: colors.onSurfaceVariant,
          iconColorSelected: colors.primary,
          dividerColor: colors.outlineVariant,
          categoryIcons: const CategoryIcons(
            recentIcon: LucideIcons.clock,
            smileyIcon: LucideIcons.smile,
            animalIcon: LucideIcons.pawPrint,
            foodIcon: LucideIcons.utensils,
            activityIcon: LucideIcons.volleyball,
            travelIcon: LucideIcons.plane,
            objectIcon: LucideIcons.lightbulb,
            symbolIcon: LucideIcons.hash,
            flagIcon: LucideIcons.flag,
          ),
        ),
        bottomActionBarConfig: const BottomActionBarConfig(enabled: false),
        skinToneConfig: SkinToneConfig(
          dialogBackgroundColor: colors.surfaceContainerHigh,
          indicatorColor: colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
