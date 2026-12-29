import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:kinline/core/widgets/section_row.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the camera or the library, then returns the chosen photos.
Future<List<File>> pickPhotos(
  BuildContext context, {
  bool allowMultiple = false,
}) async {
  final source = await showSheet<ImageSource>(
    context,
    builder: (context) => SheetFrame(
      leading: IconDot(LucideIcons.image, context.chatColors.sun),
      title: 'Add a photo',
      padding: SheetChoices.padding,
      child: SheetChoices(
        children: [
          SectionRow(
            icon: LucideIcons.camera,
            tint: context.chatColors.coral,
            label: 'Take a photo',
            opens: false,
            onTap: () => Navigator.of(context).pop(ImageSource.camera),
          ),
          SectionRow(
            icon: LucideIcons.images,
            tint: context.chatColors.lilac,
            label: 'Choose from photos',
            opens: false,
            onTap: () => Navigator.of(context).pop(ImageSource.gallery),
          ),
        ],
      ),
    ),
  );
  if (source == null) return const [];

  final picker = ImagePicker();
  const quality = 75;
  const maxSide = 2048.0;
  try {
    final picked = source == ImageSource.gallery && allowMultiple
        ? await picker.pickMultiImage(
            imageQuality: quality,
            maxWidth: maxSide,
            maxHeight: maxSide,
          )
        : [
            ?await picker.pickImage(
              source: source,
              imageQuality: quality,
              maxWidth: maxSide,
              maxHeight: maxSide,
            ),
          ];
    return [for (final image in picked) File(image.path)];
  } catch (_) {
    if (context.mounted) {
      context.showMessage(
        "Couldn't open ${source == ImageSource.camera ? 'the camera' : 'your photos'}. "
        'Allow access in Settings and try again.',
        tone: Tone.problem,
      );
    }
    return const [];
  }
}
