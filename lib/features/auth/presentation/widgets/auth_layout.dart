import 'package:flutter/services.dart';
import 'package:kinline/core/avatar/avatar_art.dart';
import 'package:kinline/core/avatar/avatar_design.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/app_logo.dart';
import 'package:kinline/core/widgets/settle_in.dart';
import 'package:kinline/core/widgets/sheet_scaffold.dart';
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
    if (isWelcome) return _Welcome(form: form);
    return SheetScaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: SafeArea(top: false, child: Center(child: form)),
      ),
    );
  }
}

/// The logo on the band, and a crowd of avatars across the edge of the sheet.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.form});

  final Widget form;

  static const _logo = 76.0;
  static const _avatar = 60.0;

  static const _crowd = [
    AvatarDesign(10, 0),
    AvatarDesign(5, 1),
    AvatarDesign(0, 2),
    AvatarDesign(4, 3),
    AvatarDesign(14, 4),
  ];

  @override
  Widget build(BuildContext context) {
    final logoTop = MediaQuery.paddingOf(context).top + Space.xxl;
    const logoBottom = Space.xl;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: context.chatColors.band,
        body: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  // The sheet starts level with the middle of the avatars.
                  Positioned.fill(
                    top: logoTop + _logo + logoBottom + _avatar / 2,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: context.colors.surface,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(Corner.card),
                        ),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(
                          top: logoTop,
                          bottom: logoBottom,
                        ),
                        child: const AppLogo(
                          size: _logo,
                          animate: true,
                          onPlum: true,
                        ),
                      ),
                      ExcludeSemantics(child: _buildCrowd(context)),
                      SafeArea(top: false, child: form),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCrowd(BuildContext context) {
    return Row(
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
                width: _avatar,
                height: _avatar,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.colors.surface,
                ),
                child: AvatarArt(design),
              ),
            ),
          ),
      ],
    );
  }
}
