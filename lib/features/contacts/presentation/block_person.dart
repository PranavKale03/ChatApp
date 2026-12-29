import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/brand_sheet.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Asks, blocks, then returns to the chat list with a way back.
Future<void> blockPerson(BuildContext context, UserProfile person) async {
  final isConfirmed = await context.confirm(
    art: _BlockArt(person),
    title: 'Block ${person.name}?',
    body:
        "They can't message you, and their chat leaves your list. "
        "They won't be told. You can unblock them in Settings.",
    action: 'Block',
  );
  if (!isConfirmed || !context.mounted) return;
  await applyBlock(context, person, message: '${person.name} is blocked.');
}

/// Blocks without asking, for when the person has already agreed to it.
Future<void> applyBlock(
  BuildContext context,
  UserProfile person, {
  required String message,
}) async {
  final contacts = context.session.contacts;
  try {
    await contacts.block(person.id);
  } catch (_) {
    if (context.mounted) {
      context.showMessage(
        "Couldn't block ${person.name}. Try again.",
        tone: Tone.problem,
      );
    }
    return;
  }
  if (!context.mounted) return;
  context.session.notifications.forget(person.id).ignore();
  context.showMessage(
    message,
    tone: Tone.success,
    action: (
      label: 'Undo',
      onPressed: () => contacts.unblock(person.id).ignore(),
    ),
  );
  Navigator.of(context).popUntil((route) => route.isFirst);
}

/// Their face, with a stop sign landing on it.
class _BlockArt extends StatelessWidget {
  const _BlockArt(this.person);

  final UserProfile person;

  @override
  Widget build(BuildContext context) => Stack(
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
              backgroundColor: context.colors.error,
              child: Icon(
                LucideIcons.ban,
                size: 17,
                color: context.colors.onError,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
