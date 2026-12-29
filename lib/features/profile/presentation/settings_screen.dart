import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/home_page.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/chat/presentation/wallpaper_sheet.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/profile/presentation/profile_screen.dart';
import 'package:kinline/features/profile/presentation/widgets/theme_picker.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.auth;
    // Don't let a slow connection hold the person here.
    await context.session.profile
        .setOnline(false)
        .timeout(const Duration(seconds: 3))
        .catchError((_) {});
    await auth.signOut();
  }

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
          _Card(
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
                    _Row(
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
          _Card(
            child: _Row(
              icon: LucideIcons.logOut,
              tint: context.chatColors.coral,
              label: 'Sign out',
              color: context.colors.error,
              onTap: () => _signOut(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.md),
      child: Material(
        color: context.colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.card),
          side: BorderSide(color: context.colors.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.tint,
    required this.label,
    required this.onTap,
    this.value,
    this.color,
  });

  final IconData icon;
  final Tint tint;
  final String label;
  final VoidCallback onTap;

  /// What is chosen now.
  final String? value;

  /// Marks an action that needs care. Other rows open something.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final quiet = context.colors.onSurfaceVariant;
    return ListTile(
      minTileHeight: 64,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: _IconDot(icon, tint),
      title: Text(
        label,
        style: context.text.titleMedium?.copyWith(color: color),
      ),
      trailing: color != null
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.xs,
              children: [
                if (value case final value?)
                  Text(
                    value,
                    style: context.text.bodyMedium?.copyWith(color: quiet),
                  ),
                Icon(LucideIcons.chevronRight, size: 20, color: quiet),
              ],
            ),
      onTap: onTap,
    );
  }
}

class _IconDot extends StatelessWidget {
  const _IconDot(this.icon, this.tint);

  final IconData icon;
  final Tint tint;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 19,
    backgroundColor: tint.fill,
    child: Icon(icon, size: 20, color: tint.ink),
  );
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
