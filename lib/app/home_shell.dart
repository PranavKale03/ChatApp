import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/floating_nav_bar.dart';
import 'package:kinline/features/contacts/presentation/chat_list_controller.dart';
import 'package:kinline/features/contacts/presentation/chats_screen.dart';
import 'package:kinline/features/contacts/presentation/new_chat_sheet.dart';
import 'package:kinline/features/contacts/presentation/people_screen.dart';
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

  ChatListController _createController() =>
      ChatListController(context.session.contacts, context.session.chats);

  @override
  void dispose() {
    _glide.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _retry() {
    final old = _controller;
    setState(() => _controller = _createController());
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
        // The new tab glides in from the side it sits on.
        body: AnimatedBuilder(
          animation: _glide,
          builder: (context, child) {
            final progress = Motion.curve.transform(_glide.value);
            return Opacity(
              opacity: progress,
              child: Transform.translate(
                offset: Offset(24 * _direction * (1 - progress), 0),
                child: child,
              ),
            );
          },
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
          builder: (context, _) => FloatingNavBar(
            selected: _tab,
            onSelected: _show,
            destinations: [
              FloatingNavDestination(
                icon: LucideIcons.messagesSquare,
                label: 'Chats',
                badge: _controller.unreadChats,
              ),
              const FloatingNavDestination(
                icon: LucideIcons.usersRound,
                label: 'People',
              ),
              const FloatingNavDestination(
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
