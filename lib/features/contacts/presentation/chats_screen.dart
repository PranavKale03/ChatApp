import 'package:kinline/app/session.dart';
import 'package:kinline/core/widgets/app_logo.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/core/widgets/page_title.dart';
import 'package:kinline/features/chat/presentation/conversation_screen.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/new_chat_sheet.dart';
import 'package:kinline/features/contacts/presentation/widgets/chat_tile.dart';
import 'package:kinline/features/contacts/presentation/widgets/contact_list_page.dart';
import 'package:material_ui/material_ui.dart';

/// Every conversation, most recent first.
class ChatsScreen extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return ContactListPage(
      header: const PageTitle(
        'Kinline',
        leading: AppLogo(size: 26, animate: true),
      ),
      searchHint: 'Search chats',
      controller: controller,
      onRetry: onRetry,
      find: controller.chatsMatching,
      itemBuilder: (thread) => ChatTile(
        thread: thread,
        myId: context.session.userId,
        onTap: () => openConversation(context, thread.peer),
      ),
      empty: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => controller.hasContacts
            ? EmptyState(
                illustration: const AppLogo(size: 72, animate: true),
                title: 'No chats yet',
                body: 'Pick someone you know and say hello.',
                action: FilledButton(
                  onPressed: onShowPeople,
                  child: const Text('See people'),
                ),
              )
            : EmptyState(
                illustration: const AppLogo(size: 72, animate: true),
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
}
