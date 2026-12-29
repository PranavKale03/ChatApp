import 'dart:developer';

import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/core/widgets/section_row.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Asks after the first sent message, when a reply is worth hearing about.
/// The phone's own question follows only a yes, because it can't be repeated.
Future<void> offerNotifications(BuildContext context, UserProfile peer) async {
  final notifications = context.session.notifications;
  try {
    if (!await notifications.shouldOffer() || !context.mounted) return;
    final isWanted = await context.confirm(
      art: _BellArt(peer),
      title: 'Know when ${peer.name.split(' ').first} replies?',
      body:
          'Kinline can tell you about new messages while the app is closed. '
          'You can change this in Settings.',
      action: 'Turn on',
      cancel: 'Not now',
      isCareful: false,
    );
    if (isWanted) await notifications.askPhone();
  } catch (error, stack) {
    log('Notifications stayed off', error: error, stackTrace: stack);
  }
}

/// Their face, with a bell that rings once.
class _BellArt extends StatelessWidget {
  const _BellArt(this.person);

  final UserProfile person;

  @override
  Widget build(BuildContext context) {
    final sun = context.chatColors.sun;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PersonAvatar(person: person, size: BrandDialog.artSize),
        Positioned(
          right: -8,
          bottom: -4,
          child: PopIn(
            delay: 380,
            from: 0,
            child: CircleAvatar(
              radius: 17,
              backgroundColor: context.colors.surface,
              child: CircleAvatar(
                radius: 14,
                backgroundColor: sun.fill,
                child: TweenAnimationBuilder(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Motion.of(
                    context,
                    const Duration(milliseconds: 1700),
                  ),
                  curve: const Interval(0.45, 1),
                  // Swings less each time, from where a bell hangs.
                  builder: (_, t, child) => Transform.rotate(
                    alignment: Alignment.topCenter,
                    angle: const ElasticOutCurve(0.25).transform(t) * 0.5 - 0.5,
                    child: child,
                  ),
                  child: Icon(LucideIcons.bell, size: 17, color: sun.ink),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Shows whether this phone allows notifications, and leads to changing it.
class NotificationRow extends StatefulWidget {
  const NotificationRow({super.key});

  @override
  State<NotificationRow> createState() => _NotificationRowState();
}

class _NotificationRowState extends State<NotificationRow> {
  late final _notifications = context.session.notifications;
  // The phone's settings can change it while the app is away.
  late final _lifecycle = AppLifecycleListener(onResume: _refresh);
  bool? _isAllowed;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    _refresh();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final isAllowed = await _notifications.isAllowed();
      final isNew = isAllowed && _isAllowed == false;
      if (mounted) setState(() => _isAllowed = isAllowed);
      if (isNew) await _notifications.connect();
    } catch (error, stack) {
      log('Notification check failed', error: error, stackTrace: stack);
    }
  }

  Future<void> _change() async {
    try {
      // Sound and pop-ups live in the phone's settings, as does turning it off.
      final isSettled = _isAllowed != true && await _notifications.askPhone();
      if (!isSettled) await _notifications.openPhoneSettings();
    } catch (error, stack) {
      log('Notification change failed', error: error, stackTrace: stack);
      if (mounted) {
        context.showMessage(
          "Couldn't finish turning on notifications. Try again.",
          tone: Tone.problem,
        );
      }
    }
    await _refresh();
  }

  @override
  Widget build(BuildContext context) => SectionRow(
    icon: _isAllowed == false ? LucideIcons.bellOff : LucideIcons.bell,
    tint: context.chatColors.coral,
    label: 'Notifications',
    value: switch (_isAllowed) {
      null => null,
      true => 'On',
      false => 'Off',
    },
    onTap: _change,
  );
}
