import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/utils/date_labels.dart';
import 'package:kinline/core/widgets/person_avatar.dart';
import 'package:kinline/core/widgets/section_card.dart';
import 'package:kinline/core/widgets/section_row.dart';
import 'package:kinline/core/widgets/settle_in.dart';
import 'package:kinline/features/contacts/data/user_profile.dart';
import 'package:kinline/features/contacts/presentation/block_person.dart';
import 'package:kinline/features/contacts/presentation/report_sheet.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Someone else's profile, opened from the chat with them.
class ContactProfileScreen extends StatelessWidget {
  const ContactProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  static const _avatar = 128.0;
  static const _ring = 6.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.chatColors.band,
      appBar: AppBar(),
      body: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight),
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // The sheet starts level with the middle of the avatar.
                Positioned.fill(
                  top: _avatar / 2 + _ring,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(Corner.card),
                      ),
                    ),
                  ),
                ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxContentWidth),
                  child: _buildContent(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final sections = [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xl),
        child: Text(
          profile.name,
          textAlign: TextAlign.center,
          style: context.text.headlineMedium,
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.sm, Space.xl, 0),
        child: _Status(profile),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xl),
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(64, 48),
            padding: const EdgeInsets.symmetric(horizontal: 28),
          ),
          // The chat is always the screen underneath.
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(LucideIcons.messageCircle, size: 20),
          label: const Text('Message'),
        ),
      ),
      _Facts(profile),
      SectionCard(
        child: Column(
          children: [
            SectionRow(
              icon: LucideIcons.flag,
              tint: context.chatColors.coral,
              label: 'Report',
              isCareful: true,
              onTap: () => reportPerson(context, profile),
            ),
            const Divider(indent: 74, endIndent: 20),
            SectionRow(
              icon: LucideIcons.ban,
              tint: context.chatColors.coral,
              label: 'Block',
              isCareful: true,
              onTap: () => blockPerson(context, profile),
            ),
          ],
        ),
      ),
    ];
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(_ring),
          decoration: BoxDecoration(
            color: context.colors.surface,
            shape: BoxShape.circle,
          ),
          child: PersonAvatar(person: profile, size: _avatar, travels: true),
        ),
        const SizedBox(height: Space.md),
        for (final (index, section) in sections.indexed)
          SettleIn(index: index, animates: true, child: section),
        SizedBox(height: MediaQuery.paddingOf(context).bottom + Space.md),
      ],
    );
  }
}

/// Green while they are here, grey with the last time they were.
class _Status extends StatelessWidget {
  const _Status(this.profile);

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final isOnline = profile.isOnline;
    final (:fill, :ink) = isOnline
        ? context.chatColors.mint
        : (
            fill: context.colors.surfaceContainer,
            ink: context.colors.onSurfaceVariant,
          );
    return DecoratedBox(
      decoration: ShapeDecoration(color: fill, shape: const StadiumBorder()),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.sm,
          children: [
            if (isOnline)
              DecoratedBox(
                decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
                child: const SizedBox.square(dimension: 8),
              ),
            Flexible(
              child: Text(
                isOnline ? 'Online' : context.lastSeenLabel(profile.lastActive),
                textAlign: TextAlign.center,
                style: context.text.labelLarge?.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Facts extends StatefulWidget {
  const _Facts(this.profile);

  final UserProfile profile;

  @override
  State<_Facts> createState() => _FactsState();
}

class _FactsState extends State<_Facts> {
  bool _copied = false;

  Future<void> _copyEmail() async {
    await Clipboard.setData(ClipboardData(text: widget.profile.email));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final UserProfile(:about, :email, :createdAt) = widget.profile;
    final tints = context.chatColors;
    final rows = [
      if (about.isNotEmpty)
        _Fact(LucideIcons.quote, tints.lilac, 'About', about),
      _Fact(
        LucideIcons.mail,
        tints.sun,
        'Email',
        email,
        onTap: _copyEmail,
        trailing: AnimatedSwitcher(
          duration: Motion.of(context, Motion.standard),
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Icon(
            _copied ? LucideIcons.check : LucideIcons.copy,
            key: ValueKey(_copied),
            semanticLabel: _copied ? 'Copied' : 'Copy email',
            size: 20,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ),
      if (createdAt != null)
        _Fact(
          LucideIcons.calendarDays,
          tints.coral,
          'On Kinline since',
          context.dayLabel(createdAt),
        ),
    ];
    return SectionCard(
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            // Lines up with the text, past the icon.
            if (index > 0) const Divider(indent: 74, endIndent: 20),
            row,
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(
    this.icon,
    this.tint,
    this.label,
    this.value, {
    this.onTap,
    this.trailing,
  });

  final IconData icon;
  final Tint tint;
  final String label;
  final String value;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: ListTile(
      minTileHeight: 72,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: IconDot(icon, tint),
      title: Text(
        label,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      // Rows that do nothing on tap can still be selected and copied.
      subtitle: onTap == null
          ? SelectableText(value, style: context.text.bodyLarge)
          : Text(value, style: context.text.bodyLarge),
      trailing: trailing,
      onTap: onTap,
    ),
  );
}
