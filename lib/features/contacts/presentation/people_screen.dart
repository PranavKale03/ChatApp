import 'package:kinline/core/widgets/empty_art.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/features/chat/presentation/conversation_screen.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/new_chat_sheet.dart';
import 'package:kinline/features/contacts/presentation/widgets/contact_list_page.dart';
import 'package:kinline/features/contacts/presentation/widgets/person_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Everyone the person has added, as a wall of faces.
class PeopleScreen extends StatelessWidget {
  const PeopleScreen({
    super.key,
    required this.controller,
    required this.onRetry,
  });

  final ChatListController controller;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ContactListPage(
      title: 'People',
      tileHeight: PersonTile.heightOf(context),
      searchHint: 'Search by name or email',
      controller: controller,
      onRetry: onRetry,
      find: controller.peopleMatching,
      itemBuilder: (thread) => PersonTile(
        person: thread.peer,
        onTap: () => openConversation(context, thread.peer),
      ),
      empty: EmptyState(
        art: const EmptyArt.people(),
        title: 'No people yet',
        body: 'Add someone with the email they use on Kinline.',
        action: FilledButton(
          onPressed: () => startNewChat(context),
          child: const Text('Add someone'),
        ),
      ),
    );
  }
}
