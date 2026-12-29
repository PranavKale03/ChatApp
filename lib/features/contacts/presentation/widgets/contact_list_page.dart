import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/core/widgets/search_field.dart';
import 'package:kinline/core/widgets/settle_in.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/widgets/chat_list_skeleton.dart';
import 'package:material_ui/material_ui.dart';

/// A title, a search field and a list, with its loading, error and empty
/// states. Chats and People are both one of these.
class ContactListPage extends StatefulWidget {
  const ContactListPage({
    super.key,
    required this.header,
    required this.searchHint,
    required this.controller,
    required this.onRetry,
    required this.find,
    required this.itemBuilder,
    required this.empty,
  });

  final Widget header;
  final String searchHint;
  final ChatListController controller;
  final VoidCallback onRetry;

  /// The rows matching a search. An empty search matches everything.
  final List<ChatThread> Function(String query) find;
  final Widget Function(ChatThread thread) itemBuilder;
  final Widget empty;

  @override
  State<ContactListPage> createState() => _ContactListPageState();
}

class _ContactListPageState extends State<ContactListPage> {
  final _search = TextEditingController();
  final _sinceFirstRows = Stopwatch();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: Column(
            children: [
              widget.header,
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  Space.sm,
                  Space.lg,
                  Space.md,
                ),
                child: SearchField(
                  controller: _search,
                  hint: widget.searchHint,
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge([widget.controller, _search]),
                  builder: (context, _) => AnimatedSwitcher(
                    duration: Motion.of(context, Motion.standard),
                    child: _buildList(context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    // Room for the floating bar, so it never covers the last row.
    final clearance = EdgeInsets.only(
      bottom: MediaQuery.paddingOf(context).bottom + Space.sm,
    );
    if (widget.controller.hasError) {
      return Padding(
        key: const ValueKey('error'),
        padding: clearance,
        child: EmptyState(
          title: "Your chats didn't load",
          body: 'Check your connection, then try again.',
          action: FilledButton(
            onPressed: widget.onRetry,
            child: const Text('Try again'),
          ),
        ),
      );
    }
    if (widget.controller.isLoading) {
      return const ChatListSkeleton(key: ValueKey('loading'));
    }
    final rows = widget.find(_search.text);
    if (rows.isEmpty) {
      return Padding(
        key: const ValueKey('empty'),
        padding: clearance,
        child: _search.text.trim().isEmpty
            ? widget.empty
            : EmptyState(
                title: 'No one matches "${_search.text.trim()}"',
                body:
                    'Check the spelling, or start a new chat with their '
                    'email.',
                action: TextButton(
                  onPressed: _search.clear,
                  child: const Text('Clear search'),
                ),
              ),
      );
    }
    // Only the first load settles in, not every search or scroll.
    _sinceFirstRows.start();
    final isFirstLoad = _sinceFirstRows.elapsed < Motion.standard;
    return ListView.builder(
      key: const ValueKey('rows'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: clearance,
      itemCount: rows.length,
      itemBuilder: (context, index) => KeyedSubtree(
        key: ValueKey(rows[index].peer.id),
        child: SettleIn(
          index: index,
          animates: isFirstLoad,
          child: widget.itemBuilder(rows[index]),
        ),
      ),
    );
  }
}
