import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// In the order of `ChatColors.wallpapers`.
const wallpaperNames = ['Plain', 'Sage', 'Mist', 'Peach', 'Rose', 'Sea'];

/// Applies a background the moment it is tapped. Opened over a chat, the chat
/// stays undimmed as the preview.
Future<void> showWallpaperSheet(BuildContext context, {bool overChat = false}) {
  final wallpaper = context.session.wallpaper;
  return showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    barrierColor: overChat ? Colors.transparent : null,
    elevation: 12,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Chat background', style: context.text.titleLarge),
            const SizedBox(height: Space.lg),
            ValueListenableBuilder(
              valueListenable: wallpaper,
              builder: (context, selected, _) => GridView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: 72,
                  mainAxisSpacing: Space.md,
                  crossAxisSpacing: Space.md,
                ),
                children: [
                  for (final (index, color)
                      in context.chatColors.wallpapers.indexed)
                    _Swatch(
                      name: wallpaperNames[index],
                      color: color,
                      isSelected: index == selected,
                      onTap: () => wallpaper.choose(index),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.name,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corner.control),
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.quick),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(Corner.control),
            border: Border.all(
              color: isSelected
                  ? context.colors.primary
                  : context.colors.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Text(name, style: context.text.labelMedium),
        ),
      ),
    );
  }
}
