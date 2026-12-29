import 'package:flutter/services.dart';
import 'package:kinline/core/avatar/avatar_art.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/select_turn.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

sealed class AvatarChoice {}

class DesignChoice extends AvatarChoice {
  DesignChoice(this.design);

  final AvatarDesign design;
}

/// They would rather use a photo.
class PhotoChoice extends AvatarChoice {}

Future<AvatarChoice?> showAvatarPicker(
  BuildContext context, {
  required AvatarDesign current,
}) => showModalBottomSheet<AvatarChoice>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (_) => _AvatarPicker(current: current),
);

class _AvatarPicker extends StatefulWidget {
  const _AvatarPicker({required this.current});

  final AvatarDesign current;

  @override
  State<_AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends State<_AvatarPicker> {
  late AvatarDesign _design = widget.current;

  void _pick(AvatarDesign design) {
    HapticFeedback.selectionClick();
    setState(() => _design = design);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.lg),
        child: Column(
          children: [
            Text('Pick your avatar', style: context.text.titleLarge),
            const SizedBox(height: Space.lg),
            SizedBox.square(
              dimension: 112,
              child: SelectTurn(
                key: ValueKey(_design.stored),
                isSelected: true,
                child: AvatarArt(_design),
              ),
            ),
            const SizedBox(height: Space.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < AvatarDesign.palettes; i++)
                  _Option(
                    label: 'Colours ${i + 1}',
                    size: 48,
                    design: AvatarDesign(_design.shape, i),
                    isSelected: i == _design.palette,
                    onTap: _pick,
                  ),
              ],
            ),
            const SizedBox(height: Space.md),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (var i = 0; i < AvatarDesign.shapes; i++)
                  Center(
                    child: _Option(
                      label: 'Pattern ${i + 1}',
                      size: 72,
                      design: AvatarDesign(i, _design.palette),
                      isSelected: i == _design.shape,
                      onTap: _pick,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Space.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(DesignChoice(_design)),
                child: const Text('Use this avatar'),
              ),
            ),
            const SizedBox(height: Space.xs),
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(PhotoChoice()),
              icon: const Icon(LucideIcons.camera, size: 20),
              label: const Text('Use a photo instead'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.label,
    required this.size,
    required this.design,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final double size;
  final AvatarDesign design;
  final bool isSelected;
  final ValueChanged<AvatarDesign> onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      label: label,
      child: InkResponse(
        onTap: () => onTap(design),
        radius: size / 2,
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.quick),
          width: size,
          height: size,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 2.5,
              color: isSelected ? context.colors.primary : Colors.transparent,
            ),
          ),
          child: AvatarArt(design),
        ),
      ),
    );
  }
}
