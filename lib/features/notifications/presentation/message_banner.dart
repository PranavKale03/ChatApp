import 'dart:async';

import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:material_ui/material_ui.dart';

/// Drops in from the top when someone writes while another screen is open.
/// Tapping it opens their chat, and pushing it up puts it away.
class MessageBanner extends StatefulWidget {
  const MessageBanner({
    super.key,
    required this.person,
    required this.text,
    required this.onOpen,
    required this.onGone,
  });

  final UserProfile person;
  final String text;
  final VoidCallback onOpen;

  /// Called once it has left the screen.
  final VoidCallback onGone;

  @override
  State<MessageBanner> createState() => _MessageBannerState();
}

class _MessageBannerState extends State<MessageBanner>
    with SingleTickerProviderStateMixin {
  late final _drop = AnimationController(
    vsync: this,
    duration: Motion.expressive,
    reverseDuration: Motion.standard,
  );
  late final _place = _drop
      .drive(CurveTween(curve: Motion.curve))
      .drive(Tween(begin: const Offset(0, -1), end: Offset.zero));
  Timer? _stay;

  @override
  void initState() {
    super.initState();
    HapticFeedback.lightImpact();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final needsTime = MediaQuery.accessibleNavigationOf(context);
      _stay = Timer(Duration(seconds: needsTime ? 10 : 5), _leave);
      if (MediaQuery.disableAnimationsOf(context)) {
        _drop.value = 1;
      } else {
        _drop.forward();
      }
    });
  }

  Future<void> _leave() async {
    _stay?.cancel();
    if (!MediaQuery.disableAnimationsOf(context)) await _drop.reverse();
    if (mounted) widget.onGone();
  }

  void _open() {
    widget.onOpen();
    _leave();
  }

  @override
  void dispose() {
    _stay?.cancel();
    _drop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.colors.brightness == Brightness.dark;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Corner.card),
      // Shadows don't show on black, so there it gets an edge instead.
      side: isDark
          ? BorderSide(color: context.colors.surfaceContainerHighest)
          : BorderSide.none,
    );
    // The top of every screen is plum, so a light card stands out there.
    final color = isDark
        ? context.colors.surfaceContainerHigh
        : context.colors.surface;
    return Align(
      alignment: Alignment.topCenter,
      child: SlideTransition(
        position: _place,
        child: SafeArea(
          bottom: false,
          minimum: const EdgeInsets.only(top: Space.sm),
          child: Dismissible(
            key: const ValueKey('banner'),
            direction: DismissDirection.up,
            onDismissed: (_) => widget.onGone(),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 480),
              // Room for the shadow, which the slide would otherwise cut off.
              margin: const EdgeInsets.fromLTRB(
                Space.md,
                Space.xs,
                Space.md,
                Space.xl,
              ),
              decoration: ShapeDecoration(
                shape: shape,
                shadows: const [
                  BoxShadow(
                    color: Color(0x33000000),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Material(
                color: color,
                shape: shape,
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  liveRegion: true,
                  button: true,
                  label: 'New message',
                  child: InkWell(
                    onTap: _open,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        14,
                        Space.md,
                        20,
                        Space.md,
                      ),
                      child: Row(
                        spacing: Space.md,
                        children: [
                          PopIn(
                            delay: 120,
                            child: PersonAvatar(
                              person: widget.person,
                              size: 48,
                              backdrop: color,
                            ),
                          ),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.person.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.titleMedium,
                                ),
                                Text(
                                  widget.text,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.bodyMedium?.copyWith(
                                    color: context.colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const BandLeaves(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
