import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/home_page.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:kinline/core/widgets/section_row.dart';
import 'package:kinline/features/auth/presentation/delete_account_screen.dart';
import 'package:kinline/features/chat/presentation/wallpaper_sheet.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/blocked_people_screen.dart';
import 'package:kinline/features/notifications/presentation/notification_choice.dart';
import 'package:kinline/features/profile/presentation/profile_screen.dart';
import 'package:kinline/features/profile/presentation/widgets/theme_picker.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.auth;
    await context.session.end();
    await auth.signOut();
  }

  static void _open(BuildContext context, Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    return HomePage(
      title: 'Settings',
      child: ListView(
        padding: EdgeInsets.only(
          top: Space.lg,
          bottom: MediaQuery.paddingOf(context).bottom + Space.lg,
        ),
        children: [
          const _Profile(),
          SectionCard(
            child: ValueListenableBuilder(
              valueListenable: context.session.wallpaper,
              builder: (context, saved, _) {
                final wallpaper = saved.clamp(0, wallpaperNames.length - 1);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, Space.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Theme', style: context.text.titleMedium),
                          const SizedBox(height: Space.md),
                          ThemePicker(wallpaper: wallpaper),
                        ],
                      ),
                    ),
                    const Divider(indent: 20, endIndent: 20),
                    SectionRow(
                      icon: LucideIcons.palette,
                      tint: context.chatColors.sun,
                      label: 'Chat background',
                      value: wallpaperNames[wallpaper],
                      onTap: () => showWallpaperSheet(context),
                    ),
                  ],
                );
              },
            ),
          ),
          SectionCard(
            child: Column(
              children: [
                const NotificationRow(),
                const Divider(indent: 74, endIndent: 20),
                SectionRow(
                  icon: LucideIcons.ban,
                  tint: context.chatColors.lilac,
                  label: 'Blocked people',
                  onTap: () => _open(context, const BlockedPeopleScreen()),
                ),
              ],
            ),
          ),
          SectionCard(
            child: Column(
              children: [
                SectionRow(
                  icon: LucideIcons.logOut,
                  tint: context.chatColors.coral,
                  label: 'Sign out',
                  isCareful: true,
                  onTap: () => _signOut(context),
                ),
                const Divider(indent: 74, endIndent: 20),
                SectionRow(
                  icon: LucideIcons.trash2,
                  tint: context.chatColors.coral,
                  label: 'Delete account',
                  isCareful: true,
                  onTap: () => _open(context, const DeleteAccountScreen()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Who is signed in, at the top of the page.
class _Profile extends StatefulWidget {
  const _Profile();

  @override
  State<_Profile> createState() => _ProfileState();
}

class _ProfileState extends State<_Profile> {
  late final _me = context.session.profile.watch();

  void _edit(UserProfile me) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => ProfileScreen(profile: me)));

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UserProfile?>(
      stream: _me,
      builder: (context, snapshot) {
        final me = snapshot.data;
        if (me == null) return const SizedBox(height: 270);
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.xl,
            Space.sm,
            Space.xl,
            Space.xl,
          ),
          child: Column(
            children: [
              GestureDetector(
                // The button below does the same for screen readers.
                excludeFromSemantics: true,
                onTap: () => _edit(me),
                child: PersonAvatar(person: me, size: 104, travels: true),
              ),
              const SizedBox(height: Space.md),
              Text(
                me.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.text.headlineMedium,
              ),
              const SizedBox(height: 2),
              Text(
                me.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              if (me.about.isNotEmpty) ...[
                const SizedBox(height: Space.sm),
                Text(
                  me.about,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge,
                ),
              ],
              const SizedBox(height: Space.lg),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
                onPressed: () => _edit(me),
                icon: const Icon(LucideIcons.pencil, size: 18),
                label: const Text('Edit profile'),
              ),
            ],
          ),
        );
      },
    );
  }
}
