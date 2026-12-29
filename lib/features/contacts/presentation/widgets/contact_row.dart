import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:material_ui/material_ui.dart';

/// The shared frame of a list row: an avatar beside [child].
class ContactRow extends StatelessWidget {
  const ContactRow({
    super.key,
    required this.person,
    required this.onTap,
    required this.child,
  });

  final UserProfile person;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(38),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.md,
              Space.md,
              Space.lg,
              Space.md,
            ),
            child: Row(
              children: [
                PersonAvatar(person: person, showPresence: true, travels: true),
                const SizedBox(width: 14),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
