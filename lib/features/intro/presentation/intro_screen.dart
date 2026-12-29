import 'dart:math';

import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/features/intro/presentation/widgets/intro_art.dart';
import 'package:kinline/features/profile/presentation/widgets/theme_picker.dart';
import 'package:material_ui/material_ui.dart';

typedef _Page = ({Widget art, String title, String body, Widget? extra});

/// What Kinline is, in three swipes. Shown once, before the first sign-in.
class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  static const List<_Page> _pages = [
    (
      art: PeopleArt(),
      title: 'One place for your people',
      body:
          'Chat one to one with family, friends and the people you work with.',
      extra: null,
    ),
    (
      art: EmailArt(),
      title: 'All you need is an email',
      body:
          'No phone number, and no copying your address book. '
          'You choose who to add.',
      extra: null,
    ),
    (
      art: AvatarsArt(),
      title: 'Make it yours',
      body: 'Start with light or dark. Your avatar and chat background can come later.',
      extra: ThemePicker(),
    ),
  ];

  final _controller = PageController();
  int _page = 0;

  bool get _isLast => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _show(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(page);
    } else {
      _controller.animateToPage(
        page,
        duration: Motion.expressive,
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show(_page - 1);
      },
      child: AnnotatedRegion(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: context.chatColors.band,
          body: LayoutBuilder(
            builder: (context, box) {
              final artHeight = box.maxHeight * 0.55;
              return Stack(
                children: [
                  // Stays put while the pages slide over it.
                  Positioned.fill(
                    top: artHeight,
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
                      Expanded(
                        child: PageView(
                          controller: _controller,
                          onPageChanged: (page) => setState(() => _page = page),
                          children: [
                            for (final page in _pages)
                              _buildPage(context, page, artHeight),
                          ],
                        ),
                      ),
                      _buildControls(context),
                    ],
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.all(Space.sm),
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: context.chatColors.onBand,
                          ),
                          onPressed: widget.onDone,
                          child: const Text('Skip'),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPage(BuildContext context, _Page page, double artHeight) {
    return Column(
      children: [
        SizedBox(
          height: artHeight,
          child: Padding(
            // Clear of the status bar and Skip.
            padding: EdgeInsets.fromLTRB(
              Space.lg,
              MediaQuery.paddingOf(context).top + Space.xxxl,
              Space.lg,
              Space.xl,
            ),
            child: ExcludeSemantics(
              child: FittedBox(
                child: MediaQuery.withNoTextScaling(
                  child: SizedBox.fromSize(size: introArtSize, child: page.art),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Space.xl,
              28,
              Space.xl,
              Space.sm,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        page.title,
                        style: context.text.headlineLarge,
                      ),
                    ),
                    const SizedBox(height: Space.sm),
                    Text(
                      page.body,
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (page.extra case final extra?) ...[
                      const SizedBox(height: Space.lg),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 300),
                          child: extra,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Space.xl,
        Space.sm,
        Space.xl,
        max(MediaQuery.paddingOf(context).bottom, Space.sm) + Space.md,
      ),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Row(
            children: [
              Semantics(
                label: 'Page ${_page + 1} of ${_pages.length}',
                child: Row(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < _pages.length; i++)
                      AnimatedContainer(
                        duration: Motion.of(context, Motion.standard),
                        curve: Motion.curve,
                        width: i == _page ? 24 : 8,
                        height: 8,
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: i == _page
                              ? context.colors.primary
                              : context.colors.outlineVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: Space.lg),
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed: _isLast ? widget.onDone : () => _show(_page + 1),
                    child: AnimatedSize(
                      duration: Motion.of(context, Motion.standard),
                      curve: Motion.curve,
                      child: Text(_isLast ? 'Get started' : 'Next'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
