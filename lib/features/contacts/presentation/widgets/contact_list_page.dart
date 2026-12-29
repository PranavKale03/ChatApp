import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/empty_art.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/core/widgets/home_page.dart';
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
    required this.title,
    required this.searchHint,
    required this.controller,
    required this.onRetry,
    required this.find,
    required this.itemBuilder,
    required this.empty,
    this.leading,
    this.top,
    this.tileHeight,
  });

  final String title;
  final Widget? leading;

  /// Sits above the rows, inside the sheet.
  final Widget? top;
  final String searchHint;
  final ChatListController controller;
  final VoidCallback onRetry;

  /// The rows matching a search. An empty search matches everything.
  final List<ChatThread> Function(String query) find;
  final Widget Function(ChatThread thread) itemBuilder;
  final Widget empty;

  /// When set, items form a wall of tiles this tall instead of rows.
  final double? tileHeight;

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
    return HomePage(
      title: widget.title,
      leading: widget.leading,
      search: SearchField(controller: _search, hint: widget.searchHint),
      child: Column(
        children: [
          ?widget.top,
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
          art: const EmptyArt.disconnected(),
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
                art: const EmptyArt.noMatch(),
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
    Widget item(BuildContext context, int index) => KeyedSubtree(
      key: ValueKey(rows[index].peer.id),
      child: SettleIn(
        index: index,
        animates: isFirstLoad,
        child: widget.itemBuilder(rows[index]),
      ),
    );
    if (widget.tileHeight case final tileHeight?) {
      return GridView.builder(
        key: const ValueKey('wall'),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: clearance.copyWith(
          left: Space.md,
          top: Space.lg,
          right: Space.md,
        ),
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 140,
          mainAxisExtent: tileHeight,
        ),
        itemCount: rows.length,
        itemBuilder: item,
      );
    }
    return ListView.builder(
      key: const ValueKey('rows'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: clearance.copyWith(top: widget.top == null ? Space.sm : 0),
      itemCount: rows.length,
      itemBuilder: item,
    );
  }
}
