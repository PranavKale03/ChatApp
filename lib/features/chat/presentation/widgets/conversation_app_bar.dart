import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/block_person.dart';
import 'package:kinline/features/contacts/presentation/report_sheet.dart';
import 'package:kinline/features/profile/presentation/contact_profile_screen.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

class ConversationAppBar extends StatefulWidget implements PreferredSizeWidget {
  const ConversationAppBar({
    super.key,
    required this.peer,
    required this.onChangeBackground,
  });

  final UserProfile peer;
  final VoidCallback onChangeBackground;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  State<ConversationAppBar> createState() => _ConversationAppBarState();
}

class _ConversationAppBarState extends State<ConversationAppBar> {
  late final _peer = context.session.contacts.watchProfile(widget.peer.id);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: _peer,
      builder: (context, snapshot) {
        final peer = snapshot.data ?? widget.peer;
        return AppBar(
          toolbarHeight: 64,
          titleSpacing: 0,
          title: InkWell(
            borderRadius: BorderRadius.circular(Corner.control),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                // A snapshot would freeze the profile's own entrance.
                allowSnapshotting: false,
                builder: (_) => ContactProfileScreen(profile: peer),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: Row(
                children: [
                  // The status is written out beside it.
                  ExcludeSemantics(
                    child: PersonAvatar(
                      person: peer,
                      size: 40,
                      showPresence: true,
                      travels: true,
                      backdrop: context.chatColors.band,
                    ),
                  ),
                  const SizedBox(width: Space.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          peer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleMedium?.copyWith(
                            color: context.chatColors.onBand,
                          ),
                        ),
                        AnimatedSwitcher(
                          duration: Motion.of(context, Motion.standard),
                          layoutBuilder: (current, previous) =>
                              Stack(children: [...previous, ?current]),
                          child: Text(
                            peer.isOnline
                                ? 'Online'
                                : context.lastSeenLabel(peer.lastActive),
                            key: ValueKey(peer.isOnline),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodySmall?.copyWith(
                              color: context.chatColors.onBand.withValues(
                                alpha: 0.78,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            PopupMenuButton<void>(
              tooltip: 'Chat options',
              icon: const Icon(LucideIcons.ellipsisVertical),
              popUpAnimationStyle: AnimationStyle(
                duration: Motion.of(context, Motion.expressive),
                curve: Motion.curve,
              ),
              itemBuilder: (_) => [
                for (final (icon, tint, label, isCareful, action) in [
                  (
                    LucideIcons.palette,
                    context.chatColors.sun,
                    'Change background',
                    false,
                    widget.onChangeBackground,
                  ),
                  (
                    LucideIcons.flag,
                    context.chatColors.coral,
                    'Report',
                    true,
                    () => reportPerson(context, peer),
                  ),
                  (
                    LucideIcons.ban,
                    context.chatColors.coral,
                    'Block',
                    true,
                    () => blockPerson(context, peer),
                  ),
                ])
                  PopupMenuItem(
                    height: 56,
                    onTap: action,
                    child: Row(
                      spacing: Space.md,
                      children: [
                        IconDot(icon, tint),
                        Flexible(
                          child: Text(
                            label,
                            style: context.text.titleSmall?.copyWith(
                              color: isCareful ? context.colors.error : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}
