import 'package:kinline/app/session.dart';
import 'package:kinline/core/widgets/app_logo.dart';
import 'package:kinline/core/widgets/empty_art.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/features/chat/presentation/conversation_screen.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/new_chat_sheet.dart';
import 'package:kinline/features/contacts/presentation/widgets/chat_filters.dart';
import 'package:kinline/features/contacts/presentation/widgets/chat_tile.dart';
import 'package:kinline/features/contacts/presentation/widgets/contact_list_page.dart';
import 'package:material_ui/material_ui.dart';

/// Every conversation, most recent first.
class ChatsScreen extends StatefulWidget {
  const ChatsScreen({
    super.key,
    required this.controller,
    required this.onRetry,
    required this.onShowPeople,
  });

  final ChatListController controller;
  final VoidCallback onRetry;
  final VoidCallback onShowPeople;

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  var _filter = ChatFilter.all;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ContactListPage(
      title: 'Kinline',
      leading: const AppLogo(size: 28, animate: true, onPlum: true),
      top: ChatFilters(
        controller: controller,
        selected: _filter,
        onSelected: (filter) => setState(() => _filter = filter),
      ),
      searchHint: 'Search chats',
      controller: controller,
      onRetry: widget.onRetry,
      find: (query) =>
          controller.chatsMatching(query).where(_filter.matches).toList(),
      itemBuilder: (thread) => ChatTile(
        thread: thread,
        myId: context.session.userId,
        onTap: () => openConversation(context, thread.peer),
      ),
      empty:
          _filter != ChatFilter.all && controller.chatsMatching('').isNotEmpty
          ? _buildNothingFiltered()
          : ListenableBuilder(
              listenable: controller,
              builder: (context, _) => controller.hasContacts
                  ? EmptyState(
                      art: const EmptyArt.chats(),
                      title: 'No chats yet',
                      body: 'Pick someone you know and say hello.',
                      action: FilledButton(
                        onPressed: widget.onShowPeople,
                        child: const Text('See people'),
                      ),
                    )
                  : EmptyState(
                      art: const EmptyArt.people(),
                      title: 'Start your first chat',
                      body: 'Add someone with the email they use on Kinline.',
                      action: FilledButton(
                        onPressed: () => startNewChat(context),
                        child: const Text('Add someone'),
                      ),
                    ),
            ),
    );
  }

  Widget _buildNothingFiltered() => EmptyState(
    // A new key plays the other scene from its start.
    key: ValueKey(_filter),
    art: _filter == ChatFilter.unread
        ? const EmptyArt.caughtUp()
        : const EmptyArt.asleep(),
    title: _filter == ChatFilter.unread
        ? "You're all caught up"
        : 'No one is online',
    body: _filter == ChatFilter.unread
        ? 'New messages will show up here.'
        : 'You can still write. They will see it when they are back.',
    action: TextButton(
      onPressed: () => setState(() => _filter = ChatFilter.all),
      child: const Text('Show all chats'),
    ),
  );
}
