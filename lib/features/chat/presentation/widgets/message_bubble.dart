import 'package:cached_network_image/cached_network_image.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/photo_viewer.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    required this.endsGroup,
    required this.onLongPress,
    this.sender,
  });

  final Message message;
  final bool isMine;
  final bool endsGroup;
  final VoidCallback onLongPress;

  /// Whose avatar to show beside the last message of a group.
  final UserProfile? sender;

  @override
  Widget build(BuildContext context) {
    final chat = context.chatColors;
    final ink = isMine ? chat.onMine : chat.onTheirs;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Corner.bubble),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: endsGroup ? Space.md : 3),
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (sender case final sender?)
              Padding(
                padding: const EdgeInsets.only(right: Space.sm),
                child: endsGroup
                    ? PersonAvatar(person: sender, size: 30)
                    : const SizedBox(width: 30),
              ),
            Flexible(
              child: LayoutBuilder(
                builder: (context, constraints) => ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: constraints.maxWidth * 0.8,
                  ),
                  child: Semantics(
                    label: isMine ? 'You' : null,
                    onLongPressHint: 'Show message options',
                    child: Material(
                      color: isMine ? chat.mine : chat.theirs,
                      shape: shape,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onLongPress: onLongPress,
                        onTap: message.isImage
                            ? () => openPhoto(context, message.body)
                            : null,
                        child: message.isImage
                            ? _Photo(message: message, isMine: isMine, ink: ink)
                            : Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                child: Wrap(
                                  alignment: WrapAlignment.end,
                                  crossAxisAlignment: WrapCrossAlignment.end,
                                  spacing: 10,
                                  children: [
                                    Text(
                                      message.body,
                                      style: context.text.bodyLarge?.copyWith(
                                        color: ink,
                                      ),
                                    ),
                                    _Meta(
                                      message: message,
                                      isMine: isMine,
                                      ink: ink,
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({
    required this.message,
    required this.isMine,
    required this.ink,
  });

  final Message message;
  final bool isMine;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    Widget box(Widget? child) => SizedBox(
      width: 240,
      height: 240,
      child: ColoredBox(
        color: context.colors.surfaceContainer,
        child: Center(child: child),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Semantics(
          label: 'Photo',
          image: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 240, maxHeight: 320),
            child: CachedNetworkImage(
              imageUrl: message.body,
              fit: BoxFit.cover,
              placeholder: (_, _) => box(null),
              errorWidget: (_, _, _) => box(
                Text(
                  "Photo didn't load",
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 9),
          child: _Meta(message: message, isMine: isMine, ink: ink),
        ),
      ],
    );
  }
}

/// The time, and for your own messages whether it arrived and was read.
class _Meta extends StatelessWidget {
  const _Meta({required this.message, required this.isMine, required this.ink});

  final Message message;
  final bool isMine;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final quiet = Color.lerp(ink, context.colors.surface, 0.22)!;
    final (icon, label) = message.isPending
        ? (LucideIcons.clock, 'Sending')
        : message.readAt != null
        ? (LucideIcons.checkCheck, 'Read')
        : (LucideIcons.check, 'Sent');

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.timeLabel(message.sentAt),
          style: context.text.labelSmall?.copyWith(color: quiet),
        ),
        if (isMine) ...[
          const SizedBox(width: Space.xs),
          AnimatedSwitcher(
            duration: Motion.of(context, Motion.standard),
            child: Icon(
              icon,
              key: ValueKey(label),
              size: 15,
              semanticLabel: label,
              color: message.readAt != null ? context.colors.primary : quiet,
            ),
          ),
        ],
      ],
    );
  }
}
