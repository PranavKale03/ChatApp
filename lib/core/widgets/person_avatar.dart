import 'package:cached_network_image/cached_network_image.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:material_ui/material_ui.dart';

/// A person's photo, or their initials on a soft tint that is always theirs.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    super.key,
    required this.person,
    this.size = 52,
    this.showPresence = false,
    this.travels = false,
  });

  final UserProfile person;
  final double size;
  final bool showPresence;

  /// Flies to the same person's photo on the next screen.
  final bool travels;

  @override
  Widget build(BuildContext context) {
    final tint = context.chatColors.avatarFor(person.id);
    final fallback = ColoredBox(
      color: tint.fill,
      child: Center(
        child: Text(
          initialsOf(person.name),
          textScaler: TextScaler.noScaling,
          style: context.text.titleMedium?.copyWith(
            color: tint.ink,
            fontSize: size * 0.36,
            height: 1,
          ),
        ),
      ),
    );

    final avatar = ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipOval(
                child: person.imageUrl.isEmpty
                    ? fallback
                    : CachedNetworkImage(
                        imageUrl: person.imageUrl,
                        fit: BoxFit.cover,
                        memCacheWidth:
                            (size * MediaQuery.devicePixelRatioOf(context))
                                .round(),
                        placeholder: (_, _) => fallback,
                        errorWidget: (_, _, _) => fallback,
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
                    border: Border.all(color: context.colors.surface, width: 2),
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

/// "Rohan Mehta" becomes "RM", "aai" becomes "A".
String initialsOf(String name) {
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return '?';
  final first = words.first.characters.first;
  final last = words.length > 1 ? words.last.characters.first : '';
  return '$first$last'.toUpperCase();
}
