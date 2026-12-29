import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/feedback.dart';
import 'package:kinline/core/widgets/empty_art.dart';
import 'package:kinline/core/widgets/empty_state.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/core/widgets/sheet_scaffold.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:material_ui/material_ui.dart';

class BlockedPeopleScreen extends StatefulWidget {
  const BlockedPeopleScreen({super.key});

  @override
  State<BlockedPeopleScreen> createState() => _BlockedPeopleScreenState();
}

class _BlockedPeopleScreenState extends State<BlockedPeopleScreen> {
  late final _ids = context.session.contacts.watchBlockedIds();

  @override
  Widget build(BuildContext context) {
    return SheetScaffold(
      title: 'Blocked people',
      body: StreamBuilder(
        stream: _ids,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const EmptyState(
              art: EmptyArt.disconnected(),
              title: "This list didn't load",
              body: 'Check your connection, then open it again.',
            );
          }
          final ids = snapshot.data;
          if (ids == null) return const SizedBox.expand();
          if (ids.isEmpty) {
            return const EmptyState(
              art: EmptyArt.safe(),
              title: 'No one is blocked',
              body:
                  'To block someone, open your chat with them and use the '
                  'menu at the top.',
            );
          }
          return ListView(
            padding: EdgeInsets.only(
              top: Space.md,
              bottom: MediaQuery.paddingOf(context).bottom + Space.md,
            ),
            children: [for (final id in ids) _Blocked(id, key: ValueKey(id))],
          );
        },
      ),
    );
  }
}

class _Blocked extends StatefulWidget {
  const _Blocked(this.id, {super.key});

  final String id;

  @override
  State<_Blocked> createState() => _BlockedState();
}

class _BlockedState extends State<_Blocked> {
  late final _person = context.session.contacts.watchProfile(widget.id);

  Future<void> _unblock(String name) async {
    // The row may be gone by the time this finishes.
    final screen = Navigator.of(context).context;
    try {
      await context.session.contacts.unblock(widget.id);
      if (screen.mounted) {
        screen.showMessage('$name is unblocked.', tone: Tone.success);
      }
    } catch (_) {
      if (screen.mounted) {
        screen.showMessage(
          "Couldn't unblock $name. Try again.",
          tone: Tone.problem,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: _person,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 72);
        }
        final person =
            snapshot.data ??
            UserProfile(id: widget.id, name: 'Deleted account', email: '');
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: Space.sm,
          ),
          child: Row(
            children: [
              PersonAvatar(person: person),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  person.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
              ),
              const SizedBox(width: Space.sm),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(64, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                ),
                onPressed: () => _unblock(person.name),
                child: Text(
                  'Unblock',
                  semanticsLabel: 'Unblock ${person.name}',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
