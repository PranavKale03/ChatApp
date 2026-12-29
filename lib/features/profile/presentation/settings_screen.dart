import 'package:kinline/app/session.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/home_page.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/features/chat/presentation/wallpaper_sheet.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/profile/presentation/profile_screen.dart';
import 'package:kinline/features/profile/presentation/widgets/theme_switch.dart';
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
          const _Card(child: _ProfileRow()),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, Space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _IconDot(
                            LucideIcons.sunMoon,
                            context.chatColors.lilac,
                          ),
                          const SizedBox(width: Space.lg),
                          Expanded(
                            child: Text(
                              'Theme',
                              style: context.text.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      const ThemeSwitch(),
                    ],
                  ),
                ),
                _Row(
                  icon: LucideIcons.palette,
                  tint: context.chatColors.sun,
                  label: 'Chat background',
                  onTap: () => showWallpaperSheet(context),
                ),
              ],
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
    this.color,
  });

  final IconData icon;
  final Tint tint;
  final String label;
  final VoidCallback onTap;

  /// Marks an action that needs care. Other rows open something.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final quiet = context.colors.onSurfaceVariant;
    return ListTile(
      minTileHeight: 60,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: _IconDot(icon, tint),
      title: Text(
        label,
        style: context.text.titleMedium?.copyWith(color: color),
      ),
      trailing: color == null
          ? Icon(LucideIcons.chevronRight, size: 20, color: quiet)
          : null,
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

class _ProfileRow extends StatefulWidget {
  const _ProfileRow();

  @override
  State<_ProfileRow> createState() => _ProfileRowState();
}

class _ProfileRowState extends State<_ProfileRow> {
  late final _me = context.session.profile.watch();

  @override
  Widget build(BuildContext context) {
    final quiet = context.colors.onSurfaceVariant;
    return StreamBuilder<UserProfile?>(
      stream: _me,
      builder: (context, snapshot) {
        final me = snapshot.data;
        if (me == null) return const SizedBox(height: 96);
        return MergeSemantics(
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProfileScreen(profile: me),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  PersonAvatar(person: me, size: 60, travels: true),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          me.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.titleLarge,
                        ),
                        Text(
                          me.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodyMedium?.copyWith(
                            color: quiet,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 20,
                    color: quiet,
                    semanticLabel: 'Edit profile',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
