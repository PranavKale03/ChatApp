import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:material_ui/material_ui.dart';

/// One person on the People wall.
class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, required this.onTap});

  /// Room for the avatar and a name on two lines.
  static double heightOf(BuildContext context) =>
      _avatar + 24 + MediaQuery.textScalerOf(context).scale(_nameSize) * 2.5;

  static const _avatar = 96.0;
  static const _nameSize = 14.0;

  final UserProfile person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Corner.card),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.xs, 0),
          child: Column(
            children: [
              PersonAvatar(
                person: person,
                size: _avatar,
                showPresence: true,
                travels: true,
              ),
              const SizedBox(height: Space.sm),
              Text(
                person.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.text.labelLarge?.copyWith(fontSize: _nameSize),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
