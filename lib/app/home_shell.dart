import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/glass_tab_bar.dart';
import 'package:kinline/core/widgets/home_page.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_screen.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/chats_screen.dart';
import 'package:kinline/features/contacts/presentation/new_chat_sheet.dart';
import 'package:kinline/features/contacts/presentation/people_screen.dart';
import 'package:kinline/features/notifications/data/chat_alert.dart';
import 'package:kinline/features/notifications/data/chat_tray.dart';
import 'package:kinline/features/notifications/presentation/message_banner.dart';
import 'package:kinline/features/profile/presentation/settings_screen.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// The signed-in home: three tabs over one floating bar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with SingleTickerProviderStateMixin {
  static const _chats = 0;
  static const _people = 1;

  late ChatListController _controller = _createController();
  int _tab = _chats;
  int _direction = 1;
  late final _glide = AnimationController(
    vsync: this,
    duration: Motion.standard,
    value: 1,
  );

  ChatListController _createController() => ChatListController(
    context.session.contacts,
    context.session.chats,
    onArrival: _announce,
  );

  late final _notifications = context.session.notifications;
  final _tapped = ChatTray.instance.tapped;
  OverlayEntry? _banner;

  @override
  void initState() {
    super.initState();
    _tapped.addListener(_openTapped);
    _controller.addListener(_introducePeople);
    // One may have started the app.
    WidgetsBinding.instance.addPostFrameCallback((_) => _openTapped());
  }

  /// Once the list is there, tells the phone about the latest chats, so their
  /// notifications look right from the first one.
  void _introducePeople() {
    if (_controller.isLoading || _controller.hasError) return;
    _controller.removeListener(_introducePeople);
    final latest = _controller.chatsMatching('').take(8).toList();
    _notifications.introduce([
      for (final chat in latest.reversed) chat.peer,
    ]).ignore();
  }

  void _announce(UserProfile peer, Message message) {
    final text = message.isImage ? ChatAlert.photoText : message.body;
    final state = WidgetsBinding.instance.lifecycleState;
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      // The server's push covers this, except in a demo.
      if (_notifications.hasServer) return;
      _notifications
          .show(
            ChatAlert(
              chat: AlertChat.of(peer, myId: context.session.userId),
              text: text,
              sentAt: message.sentAt,
            ),
          )
          .ignore();
      return;
    }
    if (_notifications.visibleChat == peer.id) return;
    _removeBanner();
    final banner = _banner = OverlayEntry(
      builder: (_) => MessageBanner(
        key: ValueKey(message.id),
        person: peer,
        text: text,
        onOpen: () => _openChat(peer),
        onGone: _removeBanner,
      ),
    );
    Navigator.of(context).overlay!.insert(banner);
  }

  void _removeBanner() {
    _banner
      ?..remove()
      ..dispose();
    _banner = null;
  }

  Future<void> _openTapped() async {
    final chat = _tapped.value;
    if (chat == null || !mounted) return;
    _tapped.value = null;
    // Left over from someone else who used this phone.
    if (chat.myId != context.session.userId) return;
    _openChat(
      UserProfile(
        id: chat.peerId,
        name: chat.name,
        email: '',
        about: '',
        imageUrl: chat.image,
      ),
    );
  }

  /// Opens on top of the current screen, so a message half written stays.
  void _openChat(UserProfile peer) {
    if (_notifications.visibleChat != peer.id) openConversation(context, peer);
  }

  @override
  void dispose() {
    _tapped.removeListener(_openTapped);
    _removeBanner();
    _glide.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _retry() {
    final old = _controller;
    setState(() => _controller = _createController());
    _controller.addListener(_introducePeople);
    old.dispose();
  }

  void _show(int tab) {
    FocusScope.of(context).unfocus();
    if (tab == _tab) return;
    setState(() {
      _direction = tab > _tab ? 1 : -1;
      _tab = tab;
    });
    if (!MediaQuery.disableAnimationsOf(context)) _glide.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Back returns to Chats before it leaves the app.
      canPop: _tab == _chats,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show(_chats);
      },
      child: Scaffold(
        extendBody: true,
        body: TabGlide(
          progress: _glide,
          direction: _direction,
          child: IndexedStack(
            index: _tab,
            children: [
              for (final (index, screen) in [
                ChatsScreen(
                  controller: _controller,
                  onRetry: _retry,
                  onShowPeople: () => _show(_people),
                ),
                PeopleScreen(controller: _controller, onRetry: _retry),
                const SettingsScreen(),
              ].indexed)
                // Chats and People show the same faces. Only the visible one
                // may send a photo flying into a chat.
                HeroMode(enabled: index == _tab, child: screen),
            ],
          ),
        ),
        bottomNavigationBar: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) => GlassTabBar(
            selected: _tab,
            onSelected: _show,
            tabs: [
              GlassTab(
                icon: LucideIcons.messagesSquare,
                label: 'Chats',
                badge: _controller.unreadChats,
              ),
              const GlassTab(icon: LucideIcons.usersRound, label: 'People'),
              const GlassTab(
                turns: 0.25,
                icon: LucideIcons.settings,
                label: 'Settings',
              ),
            ],
            action: FloatingActionButton(
              tooltip: 'New chat',
              onPressed: () => startNewChat(context),
              child: const Icon(LucideIcons.messageSquarePlus),
            ),
          ),
        ),
      ),
    );
  }
}
