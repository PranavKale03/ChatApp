import 'package:cached_network_image/cached_network_image.dart';
import 'package:kinline/core/avatar/avatar_art.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:material_ui/material_ui.dart';

/// A person's photo, or their geometric design.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    super.key,
    required this.person,
    this.size = 52,
    this.showPresence = false,
    this.travels = false,
    this.backdrop,
  });

  final UserProfile person;
  final double size;
  final bool showPresence;

  /// Flies to the same person's photo on the next screen.
  final bool travels;

  /// What the avatar sits on, if not the page, so the presence ring blends in.
  final Color? backdrop;

  @override
  Widget build(BuildContext context) {
    final chosen = AvatarDesign.tryParse(person.imageUrl);
    final art = AvatarArt(chosen ?? AvatarDesign.forId(person.id));
    final hasPhoto = chosen == null && person.imageUrl.isNotEmpty;

    final avatar = Semantics(
      label: showPresence && person.isOnline ? 'Online' : null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipOval(
                child: !hasPhoto
                    ? art
                    : CachedNetworkImage(
                        imageUrl: person.imageUrl,
                        fit: BoxFit.cover,
                        memCacheWidth:
                            (size * MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        placeholder: (_, _) => art,
                        errorWidget: (_, _, _) => art,
                      ),
              ),
            ),
            if (showPresence && person.isOnline)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: size * 0.27,
                  height: size * 0.27,
                  decoration: BoxDecoration(
                    color: context.chatColors.online,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: backdrop ?? context.colors.surface,
                      width: 2,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    if (!travels || MediaQuery.disableAnimationsOf(context)) return avatar;
    return Hero(
      tag: 'avatar-${person.id}',
      flightShuttleBuilder: (_, _, _, _, toContext) => Material(
        type: MaterialType.transparency,
        child: FittedBox(child: (toContext.widget as Hero).child),
      ),
      child: avatar,
    );
  }
}
