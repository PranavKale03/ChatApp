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

class MessageBubble extends StatefulWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    required this.endsGroup,
    required this.onLongPress,
    this.startsGroup = true,
    this.sender,
  });

  final Message message;
  final bool isMine;

  /// Neighbours from the same person a few minutes apart form a group, which
  /// shares one avatar and one time.
  final bool startsGroup;
  final bool endsGroup;
  final VoidCallback onLongPress;

  /// Whose avatar to show beside the last message of a group.
  final UserProfile? sender;

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  static const _round = Radius.circular(Corner.bubble);

  /// Where a bubble meets the next one of its group.
  static const _joined = Radius.circular(7);

  bool _isPressed = false;

  BorderRadius get _corners {
    final above = widget.startsGroup ? _round : _joined;
    final below = widget.endsGroup ? _round : _joined;
    return widget.isMine
        ? BorderRadius.only(
            topLeft: _round,
            bottomLeft: _round,
            topRight: above,
            bottomRight: below,
          )
        : BorderRadius.only(
            topRight: _round,
            bottomRight: _round,
            topLeft: above,
            bottomLeft: below,
          );
  }

  @override
  Widget build(BuildContext context) {
    final MessageBubble(:message, :isMine, :endsGroup, :sender) = widget;
    return Padding(
      padding: EdgeInsets.only(bottom: endsGroup ? 14 : 3),
      child: Row(
        mainAxisAlignment: isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (sender != null) ...[
            if (endsGroup)
              PersonAvatar(person: sender, size: 30)
            else
              const SizedBox(width: 30),
            const SizedBox(width: Space.sm),
          ],
          Flexible(
            child: FractionallySizedBox(
              widthFactor: 0.84,
              alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
              child: Align(
                alignment: isMine
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                heightFactor: 1,
                child: Semantics(
                  label: isMine ? 'You' : null,
                  onLongPressHint: 'Show message options',
                  child: AnimatedScale(
                    scale: _isPressed ? 0.96 : 1,
                    duration: Motion.of(context, Motion.standard),
                    curve: Motion.curve,
                    alignment: isMine
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: _buildBubble(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(BuildContext context) {
    final MessageBubble(:message, :isMine, :endsGroup) = widget;
    final chat = context.chatColors;
    final fill = isMine ? chat.mine : chat.theirs;
    final ink = isMine ? chat.onMine : chat.onTheirs;
    // One time per group, but a message still on its way always says so.
    final meta = endsGroup || message.isPending
        ? _Meta(
            message: message,
            isMine: isMine,
            color: Color.lerp(ink, fill, 0.22)!,
          )
        : null;

    return AnimatedContainer(
      duration: Motion.of(context, Motion.standard),
      curve: Motion.curve,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: fill, borderRadius: _corners),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onHighlightChanged: (isPressed) =>
              setState(() => _isPressed = isPressed),
          onLongPress: widget.onLongPress,
          onTap: message.isImage
              ? () => openPhoto(context, message.body)
              : null,
          child: message.isImage
              ? _Photo(url: message.body, meta: meta)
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
                        style: context.text.bodyLarge?.copyWith(color: ink),
                      ),
                      ?meta,
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.meta});

  final String url;
  final Widget? meta;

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
              imageUrl: url,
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
        if (meta case final meta?)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 9),
            child: meta,
          ),
      ],
    );
  }
}

/// The time, and for your own messages whether it arrived and was read.
class _Meta extends StatelessWidget {
  const _Meta({
    required this.message,
    required this.isMine,
    required this.color,
  });

  final Message message;
  final bool isMine;
  final Color color;

  @override
  Widget build(BuildContext context) {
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
          style: context.text.labelSmall?.copyWith(color: color),
        ),
        if (isMine) ...[
          const SizedBox(width: Space.xs),
          AnimatedSwitcher(
            duration: Motion.of(context, Motion.standard),
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: Icon(
              icon,
              key: ValueKey(label),
              size: 15,
              semanticLabel: label,
              color: message.readAt != null ? context.chatColors.read : color,
            ),
          ),
        ],
      ],
    );
  }
}
