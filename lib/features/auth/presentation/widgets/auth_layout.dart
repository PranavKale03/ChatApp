import 'package:flutter/services.dart';
import 'package:kinline/core/avatar/avatar_art.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/app_logo.dart';
import 'package:kinline/core/widgets/settle_in.dart';
import 'package:material_ui/material_ui.dart';

/// The shared frame of the sign-in, sign-up and reset screens.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.isWelcome = false,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  /// Opens with the logo and a crowd of avatars.
  final bool isWelcome;

  @override
  Widget build(BuildContext context) {
    final form = Padding(
      padding: const EdgeInsets.all(Space.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: context.text.headlineLarge),
            ),
            const SizedBox(height: Space.sm),
            Text(
              subtitle,
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Space.xl),
            ...children,
          ],
        ),
      ),
    );
    if (isWelcome) {
      return AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Column(
              children: [
                const _Welcome(),
                SafeArea(top: false, child: form),
              ],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: form,
          ),
        ),
      ),
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome();

  static const _crowd = [
    AvatarDesign(10, 0),
    AvatarDesign(5, 1),
    AvatarDesign(0, 2),
    AvatarDesign(4, 3),
    AvatarDesign(14, 4),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.chatColors.band,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(Corner.sheet),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, Space.xxl, 0, Space.xl),
          child: Column(
            children: [
              const AppLogo(size: 76, animate: true, onPlum: true),
              const SizedBox(height: Space.xl),
              ExcludeSemantics(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final (index, design) in _crowd.indexed)
                      // Overlaps its neighbour a little, like a group photo.
                      Align(
                        widthFactor: 0.86,
                        child: SettleIn(
                          index: index + 3,
                          animates: true,
                          child: Container(
                            width: 60,
                            height: 60,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: context.chatColors.band,
                            ),
                            child: AvatarArt(design),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
