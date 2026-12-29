import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:gal/gal.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:kinline/core/widgets/section_row.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_controller.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/report_sheet.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

enum _Action { copy, save, edit, delete, report }

Future<void> showMessageActions(
  BuildContext context, {
  required Message message,
  required UserProfile peer,
  required ConversationController controller,
}) async {
  HapticFeedback.selectionClick().ignore();
  final action = await showSheet<_Action>(
    context,
    builder: (_) => _MessageActions(
      message: message,
      peer: peer,
      isMine: message.fromId == controller.myId,
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _Action.copy:
      await Clipboard.setData(ClipboardData(text: message.body));
      if (context.mounted) {
        context.showMessage('Copied.', tone: Tone.success);
      }
    case _Action.save:
      await _saveImage(context, message.body);
    case _Action.edit:
      controller.startEditing(message);
    case _Action.delete:
      await _delete(context, message, controller);
    case _Action.report:
      await reportPerson(context, peer, message: message);
  }
}

Future<void> _saveImage(BuildContext context, String url) async {
  (String, Tone) result;
  try {
    if (!await Gal.hasPermission()) await Gal.requestPermission();
    final file = await DefaultCacheManager().getSingleFile(url);
    await Gal.putImage(file.path);
    result = ('Saved to your photos.', Tone.success);
  } on GalException catch (error) {
    result = (
      error.type == GalExceptionType.permissionDenied
          ? 'Allow photo access in Settings to save this.'
          : "Couldn't save the photo. Try again.",
      Tone.problem,
    );
  } catch (_) {
    result = ("Couldn't save the photo. Try again.", Tone.problem);
  }
  if (context.mounted) context.showMessage(result.$1, tone: result.$2);
}

Future<void> _delete(
  BuildContext context,
  Message message,
  ConversationController controller,
) async {
  final isConfirmed = await context.confirm(
    art: Builder(
      builder: (context) =>
          IconDot(LucideIcons.trash2, context.chatColors.coral, size: 76),
    ),
    title: 'Delete this message?',
    body: 'It will be removed for both of you.',
    action: 'Delete',
    cancel: 'Keep',
  );
  if (!isConfirmed) return;
  try {
    await controller.delete(message);
  } catch (_) {
    if (context.mounted) {
      context.showMessage(
        "Couldn't delete the message. Try again.",
        tone: Tone.problem,
      );
    }
  }
}

class _MessageActions extends StatelessWidget {
  const _MessageActions({
    required this.message,
    required this.peer,
    required this.isMine,
  });

  final Message message;
  final UserProfile peer;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final tints = context.chatColors;
    final readAt = message.readAt;
    Widget choice(
      _Action action,
      IconData icon,
      Tint tint,
      String label, {
      bool isCareful = false,
    }) => SectionRow(
      icon: icon,
      tint: tint,
      label: label,
      isCareful: isCareful,
      opens: false,
      onTap: () => Navigator.of(context).pop(action),
    );
    return SheetFrame(
      leading: IconDot(
        message.isImage ? LucideIcons.image : LucideIcons.messageCircle,
        isMine ? tints.lilac : tints.sun,
      ),
      title: isMine ? 'Your message' : 'From ${peer.name}',
      subtitle: message.isImage
          ? 'Photo'
          : message.body.replaceAll(RegExp(r'\s+'), ' '),
      subtitleLines: 2,
      padding: SheetChoices.padding,
      child: SheetChoices(
        children: [
          if (message.isImage)
            choice(
              _Action.save,
              LucideIcons.download,
              tints.mint,
              'Save to photos',
            )
          else
            choice(_Action.copy, LucideIcons.copy, tints.mint, 'Copy'),
          if (isMine && !message.isImage)
            choice(_Action.edit, LucideIcons.pencil, tints.sun, 'Edit'),
          if (isMine)
            choice(
              _Action.delete,
              LucideIcons.trash2,
              tints.coral,
              'Delete',
              isCareful: true,
            )
          else
            choice(
              _Action.report,
              LucideIcons.flag,
              tints.coral,
              'Report',
              isCareful: true,
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, Space.md, 20, Space.sm),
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
    );
  }
}
