import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// The frame every home tab shares: a plum band with the title, and a rounded
/// sheet of content that glides in when the tab is opened.
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.search,
  });

  final String title;
  final Widget? leading;
  final Widget? search;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final chat = context.chatColors;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: chat.band,
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: _Centered(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.lg,
                    Space.sm,
                    Space.lg,
                    Space.lg,
                  ),
                  child: Column(
                    children: [
                      _buildTitle(context),
                      if (search != null) ...[
                        const SizedBox(height: Space.sm),
                        search!,
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: Material(
                color: context.colors.surface,
                clipBehavior: Clip.antiAlias,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(Corner.card),
                ),
                child: _Glide(child: _Centered(child: child)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        child: Row(
          children: [
            if (leading != null) ...[
              ExcludeSemantics(child: leading),
              const SizedBox(width: Space.md),
            ],
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: context.text.headlineMedium?.copyWith(
                    color: context.chatColors.onBand,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: maxContentWidth),
      child: child,
    ),
  );
}

/// Tells the open [HomePage] how far along the tab change is.
class TabGlide extends InheritedWidget {
  const TabGlide({
    super.key,
    required this.progress,
    required this.direction,
    required super.child,
  });

  final Animation<double> progress;

  /// 1 when moving to a tab on the right, -1 to the left.
  final int direction;

  @override
  bool updateShouldNotify(TabGlide old) => old.direction != direction;
}

class _Glide extends StatelessWidget {
  const _Glide({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final glide = context.dependOnInheritedWidgetOfExactType<TabGlide>();
    if (glide == null) return child;
    return AnimatedBuilder(
      animation: glide.progress,
      child: child,
      builder: (context, child) {
        final progress = Motion.curve.transform(glide.progress.value);
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(28 * glide.direction * (1 - progress), 0),
            child: child,
          ),
        );
      },
    );
  }
}
