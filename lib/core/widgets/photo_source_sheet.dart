import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Asks for the camera or the library, then returns the chosen photos.
Future<List<File>> pickPhotos(
  BuildContext context, {
  bool allowMultiple = false,
}) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (source, icon, label) in const [
            (ImageSource.camera, LucideIcons.camera, 'Take a photo'),
            (ImageSource.gallery, LucideIcons.images, 'Choose from photos'),
          ])
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 24),
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.of(context).pop(source),
            ),
          const SizedBox(height: 8),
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
      );
    }
    return const [];
  }
}
