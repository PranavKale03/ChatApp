import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/empty_art.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/core/widgets/settle_in.dart';
import 'package:kinline/features/chat/data/message.dart';
import 'package:kinline/features/chat/presentation/conversation_controller.dart';
import 'package:kinline/features/chat/presentation/message_actions_sheet.dart';
import 'package:kinline/features/chat/presentation/wallpaper_sheet.dart';
import 'package:kinline/features/chat/presentation/widgets/composer.dart';
import 'package:kinline/features/chat/presentation/widgets/conversation_app_bar.dart';
import 'package:kinline/features/chat/presentation/widgets/day_divider.dart';
import 'package:kinline/features/chat/presentation/widgets/jump_to_newest.dart';
import 'package:kinline/features/chat/presentation/widgets/message_bubble.dart';
import 'package:kinline/features/chat/presentation/widgets/message_entrance.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/notifications/presentation/notification_choice.dart';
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
  final _scroll = ScrollController();
  final _sinceFirstMessages = Stopwatch();
  String? _newestId;
  late final _notifications = context.session.notifications;
  late final _lifecycle = AppLifecycleListener(
    onResume: _updateVisibility,
    onPause: _updateVisibility,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _controller.addListener(_followOwnMessages);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Runs again when another screen covers this one, or leaves it.
    _isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    _updateVisibility();
  }

  bool _isOnTop = true;

  /// A chat under another screen isn't being read.
  void _updateVisibility() {
    final id = widget.peer.id;
    if (_isOnTop) {
      _notifications.visibleChat = id;
    } else if (_notifications.visibleChat == id) {
      _notifications.visibleChat = null;
    }
    final state = WidgetsBinding.instance.lifecycleState;
    final isVisible = _isOnTop && state != AppLifecycleState.paused;
    _controller.isVisible = isVisible;
    if (isVisible) _notifications.seen(widget.peer).ignore();
  }

  @override
  void dispose() {
    if (_notifications.visibleChat == widget.peer.id) {
      _notifications.visibleChat = null;
    }
    _lifecycle.dispose();
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Sending from further up the chat returns to the message just sent.
  void _followOwnMessages() {
    final newest = _controller.messages?.firstOrNull;
    if (newest == null || newest.id == _newestId) return;
    final isFirstLoad = _newestId == null;
    _newestId = newest.id;
    if (!isFirstLoad && newest.fromId == _controller.myId) _scrollToNewest();
  }

  void _scrollToNewest() {
    if (!_scroll.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpTo(0);
    } else {
      _scroll.animateTo(0, duration: Motion.expressive, curve: Motion.curve);
    }
  }

  Future<void> _sayHello() async {
    try {
      await _controller.submit('Hi ${widget.peer.name.split(' ').first} 👋');
    } catch (_) {
      if (mounted) {
        context.showMessage("That didn't send. Try again.", tone: Tone.problem);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.chatColors.band,
      // The composer carries the keyboard's height itself, so messages can
      // run on behind its glass.
      resizeToAvoidBottomInset: false,
      extendBody: true,
      appBar: ConversationAppBar(
        peer: widget.peer,
        onChangeBackground: () => showWallpaperSheet(context, overChat: true),
      ),
      body: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Corner.card),
        ),
        child: ValueListenableBuilder(
          valueListenable: context.session.wallpaper,
          builder: (context, wallpaper, child) {
            final options = context.chatColors.wallpapers;
            return AnimatedContainer(
              duration: Motion.of(context, Motion.standard),
              color: options[wallpaper.clamp(0, options.length - 1)],
              child: child,
            );
          },
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => _buildMessages(context),
                  ),
                  JumpToNewest(scroll: _scroll, onPressed: _scrollToNewest),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Composer(
          controller: _controller,
          onSent: () => offerNotifications(context, widget.peer),
        ),
      ),
    );
  }

  Widget _buildMessages(BuildContext context) {
    final messages = _controller.messages;
    // The composer's height, keyboard included.
    final clearance = MediaQuery.paddingOf(context).bottom;
    if (_controller.hasError) {
      return Padding(
        padding: EdgeInsets.only(bottom: clearance),
        child: EmptyState(
          art: const EmptyArt.disconnected(),
          title: "This chat didn't load",
          body: 'Check your connection, then try again.',
          action: FilledButton(
            onPressed: _controller.retry,
            child: const Text('Try again'),
          ),
        ),
      );
    }
    if (messages == null) return const SizedBox.expand();
    if (messages.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(bottom: clearance),
        child: EmptyState(
          art: EmptyArt.hello(widget.peer),
          title: 'You and ${widget.peer.name}',
          body: 'Nothing here yet. Break the ice.',
          action: FilledButton.tonal(
            onPressed: _sayHello,
            child: const Text('Say hello'),
          ),
        ),
      );
    }

    // Only the first load rises in, not what scrolling brings back.
    _sinceFirstMessages.start();
    final isFirstLoad = _sinceFirstMessages.elapsed < Motion.standard;
    final indexes = {
      for (final (index, message) in messages.indexed) message.id: index,
    };
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        Space.md,
        Space.sm,
        Space.md,
        clearance + Space.xs,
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
          child: SettleIn(
            index: index,
            animates: isFirstLoad,
            child: Column(
              children: [
                if (older == null || !_isSameDay(older, message))
                  DayDivider(label: context.dayLabel(message.sentAt)),
                MessageBubble(
                  sender: message.fromId == _controller.myId
                      ? null
                      : widget.peer,
                  message: message,
                  isMine: message.fromId == _controller.myId,
                  startsGroup: !_isSameGroup(older, message),
                  endsGroup: !_isSameGroup(message, newer),
                  onLongPress: () => showMessageActions(
                    context,
                    message: message,
                    peer: widget.peer,
                    controller: _controller,
                  ),
                ),
              ],
            ),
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
