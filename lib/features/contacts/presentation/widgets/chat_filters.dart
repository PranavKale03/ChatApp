import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/select_turn.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

enum ChatFilter {
  all('All chats', LucideIcons.messagesSquare),
  unread('Unread', LucideIcons.mail),
  online('Online', LucideIcons.radio);

  const ChatFilter(this.label, this.icon);

  final String label;
  final IconData icon;

  bool matches(ChatThread thread) => switch (this) {
    all => true,
    unread => thread.unread > 0,
    online => thread.peer.isOnline,
  };

  Tint _tint(ChatColors colors) => switch (this) {
    all => colors.lilac,
    unread => colors.coral,
    online => colors.mint,
  };
}

/// Three bright tiles that count the chats and narrow the list to them.
class ChatFilters extends StatelessWidget {
  const ChatFilters({
    super.key,
    required this.controller,
    required this.selected,
    required this.onSelected,
  });

  final ChatListController controller;
  final ChatFilter selected;
  final ValueChanged<ChatFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.lg,
        Space.lg,
        Space.sm,
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final chats = controller.chatsMatching('');
          return Row(
            spacing: 10,
            children: [
              for (final filter in ChatFilter.values)
                Expanded(
                  child: _Tile(
                    filter: filter,
                    count: controller.isLoading
                        ? null
                        : chats.where(filter.matches).length,
                    isSelected: filter == selected,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelected(filter);
                    },
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.filter,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final ChatFilter filter;

  /// Null until the chats have loaded.
  final int? count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tint = filter._tint(context.chatColors);
    final radius = BorderRadius.circular(Corner.bubble);
    // Three tiles share one row, so their text can only grow so far.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      label: count == null ? filter.label : '${filter.label}, $count',
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.of(context, Motion.standard),
        decoration: BoxDecoration(
          color: tint.fill,
          borderRadius: radius,
          border: Border.all(
            width: 2,
            color: isSelected ? tint.ink : tint.fill,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SelectTurn(
                        isSelected: isSelected,
                        child: Icon(filter.icon, size: 20, color: tint.ink),
                      ),
                      AnimatedSwitcher(
                        duration: Motion.of(context, Motion.standard),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(scale: animation, child: child),
                        child: Text(
                          '${count ?? ''}',
                          key: ValueKey(count),
                          textScaler: scaler,
                          style: context.text.titleLarge?.copyWith(
                            color: tint.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    filter.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textScaler: scaler,
                    style: context.text.labelMedium?.copyWith(color: tint.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
