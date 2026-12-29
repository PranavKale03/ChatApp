import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/widgets/contact_row.dart';
import 'package:material_ui/material_ui.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, required this.onTap});

  final UserProfile person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasOwnAbout =
        person.about.isNotEmpty && person.about != UserProfile.defaultAbout;
    return ContactRow(
      person: person,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            person.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.titleMedium,
          ),
          const SizedBox(height: 3),
          Text(
            hasOwnAbout ? person.about : person.email,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
