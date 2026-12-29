import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:gal/gal.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_controller.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

enum _Action { copy, save, edit, delete }

Future<void> showMessageActions(
  BuildContext context, {
  required Message message,
  required ConversationController controller,
}) async {
  HapticFeedback.selectionClick().ignore();
  final action = await showModalBottomSheet<_Action>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _MessageActions(
      message: message,
      isMine: message.fromId == controller.myId,
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _Action.copy:
      await Clipboard.setData(ClipboardData(text: message.body));
      if (context.mounted) context.showMessage('Copied.');
    case _Action.save:
      await _saveImage(context, message.body);
    case _Action.edit:
      controller.startEditing(message);
    case _Action.delete:
      await _delete(context, message, controller);
  }
}

Future<void> _saveImage(BuildContext context, String url) async {
  String result;
  try {
    if (!await Gal.hasPermission()) await Gal.requestPermission();
    final file = await DefaultCacheManager().getSingleFile(url);
    await Gal.putImage(file.path);
    result = 'Saved to your photos.';
  } on GalException catch (error) {
    result = error.type == GalExceptionType.permissionDenied
        ? 'Allow photo access in Settings to save this.'
        : "Couldn't save the photo. Try again.";
  } catch (_) {
    result = "Couldn't save the photo. Try again.";
  }
  if (context.mounted) context.showMessage(result);
}

Future<void> _delete(
  BuildContext context,
  Message message,
  ConversationController controller,
) async {
  final isConfirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Delete this message?'),
      content: const Text('It will be removed for both of you.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Keep'),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: context.colors.error),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  if (isConfirmed != true) return;
  try {
    await controller.delete(message);
  } catch (_) {
    if (context.mounted) {
      context.showMessage("Couldn't delete the message. Try again.");
    }
  }
}

class _MessageActions extends StatelessWidget {
  const _MessageActions({required this.message, required this.isMine});

  final Message message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final readAt = message.readAt;
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (message.isImage)
              const _Option(
                _Action.save,
                LucideIcons.download,
                'Save to photos',
              )
            else
              const _Option(_Action.copy, LucideIcons.copy, 'Copy'),
            if (isMine && !message.isImage)
              const _Option(_Action.edit, LucideIcons.pencil, 'Edit'),
            if (isMine)
              _Option(
                _Action.delete,
                LucideIcons.trash2,
                'Delete',
                color: context.colors.error,
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                Space.md,
                Space.xl,
                Space.lg,
              ),
              child: Text(
                'Sent ${context.momentLabel(message.sentAt)}\n'
                '${readAt == null ? 'Not read yet' : 'Read ${context.momentLabel(readAt)}'}',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option(this.action, this.icon, this.label, {this.color});

  final _Action action;
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: Space.xl),
      iconColor: color,
      textColor: color,
      leading: Icon(icon),
      title: Text(label),
      onTap: () => Navigator.of(context).pop(action),
    );
  }
}
