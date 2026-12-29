import 'dart:math';

import 'package:kinline/core/avatar/avatar_art.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/settle_in.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

/// Each picture is laid out at this size, then scaled to the space there is.
const introArtSize = Size(340, 290);

Widget _avatar(AvatarDesign design, double size) =>
    SizedBox.square(dimension: size, child: AvatarArt(design));

/// Family, a friend, work and you, talking.
class PeopleArt extends StatelessWidget {
  const PeopleArt({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = context.chatColors;
    final lines = [
      (const AvatarDesign(5, 4), 'Dinner at 8?', chat.coral, false),
      (const AvatarDesign(10, 1), 'Beach this weekend?', chat.sun, false),
      (
        const AvatarDesign(12, 3),
        'The build is ready to test',
        chat.mint,
        false,
      ),
      (const AvatarDesign(0, 0), 'On my way!', chat.lilac, true),
    ];
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (index, (design, text, tint, isMine)) in lines.indexed)
          SettleIn(
            index: index * 3,
            animates: true,
            child: Row(
              textDirection: isMine ? TextDirection.rtl : TextDirection.ltr,
              children: [
                _avatar(design, 54),
                const SizedBox(width: 10),
                Flexible(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: tint.fill,
                      borderRadius: BorderRadius.circular(Corner.bubble),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 13,
                      ),
                      child: Text(
                        text,
                        style: context.text.titleMedium?.copyWith(
                          color: tint.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// An email types itself out, and the person it belongs to turns up.
class EmailArt extends StatelessWidget {
  const EmailArt({super.key});

  static const _email = 'meera@example.com';

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Motion.of(context, const Duration(milliseconds: 1900)),
      builder: (context, progress, _) {
        final typed = const Interval(0.15, 0.65).transform(progress);
        final found = const Interval(
          0.72,
          1,
          curve: Motion.curve,
        ).transform(progress);
        final letters = (_email.length * typed).round();
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildField(context, _email.substring(0, letters)),
            const SizedBox(height: 18),
            Opacity(
              opacity: found,
              child: Transform.translate(
                offset: Offset(0, -28 * (1 - found)),
                child: Transform.scale(
                  scale: 0.9 + 0.1 * found,
                  child: _buildPerson(context),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildField(BuildContext context, String text) {
    final ink = context.chatColors.onBand;
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: ShapeDecoration(
        color: ink.withValues(alpha: 0.14),
        shape: const StadiumBorder(),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.mail, size: 22, color: ink),
          const SizedBox(width: 14),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              style: context.text.titleMedium?.copyWith(color: ink),
            ),
          ),
          Container(
            width: 2,
            height: 24,
            margin: const EdgeInsets.only(left: 2),
            color: AppColors.coral,
          ),
        ],
      ),
    );
  }

  Widget _buildPerson(BuildContext context) {
    final mint = context.chatColors.mint;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(Corner.card),
      ),
      child: Row(
        children: [
          _avatar(const AvatarDesign(1, 0), 72),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Meera Joshi', style: context.text.titleLarge),
                const SizedBox(height: 2),
                Text(
                  'Ready to chat',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          CircleAvatar(
            radius: 20,
            backgroundColor: mint.fill,
            child: Icon(LucideIcons.check, size: 22, color: mint.ink),
          ),
        ],
      ),
    );
  }
}

/// A ring of avatars opening out from the one in the middle.
class AvatarsArt extends StatelessWidget {
  const AvatarsArt({super.key});

  static const _around = [
    AvatarDesign(14, 4),
    AvatarDesign(6, 0),
    AvatarDesign(4, 3),
    AvatarDesign(8, 1),
    AvatarDesign(15, 2),
    AvatarDesign(3, 4),
    AvatarDesign(13, 1),
    AvatarDesign(7, 3),
  ];

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Motion.of(context, const Duration(milliseconds: 1000)),
      curve: Motion.curve,
      builder: (context, open, _) => Stack(
        alignment: Alignment.center,
        children: [
          for (final (index, design) in _around.indexed)
            Transform.translate(
              offset: Offset.fromDirection(
                // Unwinds a quarter turn on the way out.
                2 * pi * index / _around.length - pi / 2 * (2 - open),
                1,
              ).scale(136 * open, 112 * open),
              child: _avatar(design, 64),
            ),
          _avatar(const AvatarDesign(10, 2), 112),
        ],
      ),
    );
  }
}
