import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_controller.dart';
import 'package:kinline/features/chat/presentation/message_actions_sheet.dart';
import 'package:kinline/features/chat/presentation/wallpaper_sheet.dart';
import 'package:kinline/features/chat/presentation/widgets/composer.dart';
import 'package:kinline/features/chat/presentation/widgets/conversation_app_bar.dart';
import 'package:kinline/features/chat/presentation/widgets/day_divider.dart';
import 'package:kinline/features/chat/presentation/widgets/message_bubble.dart';
import 'package:kinline/features/chat/presentation/widgets/message_entrance.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:material_ui/material_ui.dart';

void openConversation(BuildContext context, UserProfile peer) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => ConversationScreen(peer: peer)));

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.peer});

  final UserProfile peer;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  late final _controller = ConversationController(
    context.session.chats,
    widget.peer.id,
  );
  late final _lifecycle = AppLifecycleListener(
    onResume: () => _controller.isVisible = true,
    onPause: () => _controller.isVisible = false,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sayHello() async {
    try {
      await _controller.submit('Hi ${widget.peer.name.split(' ').first} 👋');
    } catch (_) {
      if (mounted) context.showMessage("That didn't send. Try again.");
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: context.session.wallpaper,
      builder: (context, wallpaper, child) {
        final options = context.chatColors.wallpapers;
        return AnimatedContainer(
          duration: Motion.of(context, Motion.standard),
          color: options[wallpaper.clamp(0, options.length - 1)],
          child: child,
        );
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ConversationAppBar(
          peer: widget.peer,
          onChangeBackground: () => showWallpaperSheet(context, overChat: true),
        ),
        body: Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => _buildMessages(context),
                  ),
                ),
              ),
            ),
            Composer(controller: _controller),
          ],
        ),
      ),
    );
  }

  Widget _buildMessages(BuildContext context) {
    final messages = _controller.messages;
    if (_controller.hasError) {
      return EmptyState(
        title: "This chat didn't load",
        body: 'Check your connection, then try again.',
        action: FilledButton(
          onPressed: _controller.retry,
          child: const Text('Try again'),
        ),
      );
    }
    if (messages == null) return const SizedBox.expand();
    if (messages.isEmpty) {
      return EmptyState(
        illustration: PersonAvatar(person: widget.peer, size: 80),
        title: 'You and ${widget.peer.name}',
        body: 'Nothing here yet. Break the ice.',
        action: FilledButton.tonal(
          onPressed: _sayHello,
          child: const Text('Say hello'),
        ),
      );
    }

    final indexes = {
      for (final (index, message) in messages.indexed) message.id: index,
    };
    return ListView.builder(
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      itemCount: messages.length,
      findChildIndexCallback: (key) => indexes[(key as ValueKey<String>).value],
      itemBuilder: (context, index) {
        final message = messages[index];
        final newer = index == 0 ? null : messages[index - 1];
        final older = index + 1 < messages.length ? messages[index + 1] : null;
        return MessageEntrance(
          key: ValueKey(message.id),
          isMine: message.fromId == _controller.myId,
          isArriving: () => _controller.takeArrival(message.id),
          child: Column(
            children: [
              if (older == null || !_isSameDay(older, message))
                DayDivider(label: context.dayLabel(message.sentAt)),
              MessageBubble(
                sender: message.fromId == _controller.myId ? null : widget.peer,
                message: message,
                isMine: message.fromId == _controller.myId,
                endsGroup: !_isSameGroup(message, newer),
                onLongPress: () => showMessageActions(
                  context,
                  message: message,
                  controller: _controller,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static bool _isSameDay(Message a, Message b) =>
      daysBetween(a.sentAt, b.sentAt) == 0;

  /// Messages from one person within five minutes sit together.
  static bool _isSameGroup(Message? older, Message? newer) =>
      older != null &&
      newer != null &&
      older.fromId == newer.fromId &&
      _isSameDay(older, newer) &&
      newer.sentAt.difference(older.sentAt).inMinutes < 5;
}
