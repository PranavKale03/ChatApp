import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/widgets/contact_row.dart';
import 'package:material_ui/material_ui.dart';

class ChatTile extends StatelessWidget {
  const ChatTile({
    super.key,
    required this.thread,
    required this.myId,
    required this.onTap,
  });

  final ChatThread thread;
  final String myId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ChatThread(:peer, :lastMessage, :unread) = thread;
    final hasUnread = unread > 0;
    final quiet = context.colors.onSurfaceVariant;

    return ContactRow(
      person: peer,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  peer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
              ),
              if (lastMessage != null) ...[
                const SizedBox(width: Space.sm),
                Text(
                  context.listLabel(lastMessage.sentAt),
                  // Leaves room for the name at the largest sizes.
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                  style: context.text.bodySmall?.copyWith(
                    color: hasUnread ? context.colors.primary : quiet,
                    fontWeight: hasUnread ? FontWeight.w600 : null,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 3),
          ConstrainedBox(
            // Keeps rows level whether or not there is a badge.
            constraints: BoxConstraints(
              minHeight: MediaQuery.textScalerOf(context).scale(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _preview(lastMessage),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: hasUnread ? context.colors.onSurface : quiet,
                      fontWeight: hasUnread ? FontWeight.w500 : null,
                    ),
                  ),
                ),
                _UnreadBadge(count: unread),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _preview(Message? message) {
    if (message == null) return 'Say hello';
    final text = message.isImage ? 'Photo' : message.body.replaceAll('\n', ' ');
    return message.fromId == myId ? 'You: $text' : text;
  }
}

class _UnreadBadge extends StatelessWidget {
  const _UnreadBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    // Grows with the text in both directions, so one digit stays a circle.
    final size = MediaQuery.textScalerOf(context).scale(22);
    return AnimatedSwitcher(
      duration: Motion.of(context, Motion.standard),
      switchInCurve: Motion.curve,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: count == 0
          ? const SizedBox.shrink()
          : Container(
              key: ValueKey(count),
              height: size,
              constraints: BoxConstraints(minWidth: size),
              margin: const EdgeInsets.only(left: Space.sm),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: context.colors.tertiary,
                shape: const StadiumBorder(),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                semanticsLabel: '$count unread',
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onTertiary,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
    );
  }
}
