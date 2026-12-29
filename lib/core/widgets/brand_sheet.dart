import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/settle_in.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a [SheetFrame] from the bottom of the screen.
Future<T?> showSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  Color? barrierColor,
}) => showModalBottomSheet<T>(
  context: context,
  useSafeArea: true,
  isScrollControlled: true,
  barrierColor: barrierColor,
  sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : const AnimationStyle(
          duration: Motion.expressive,
          reverseDuration: Motion.standard,
          curve: Motion.curve,
        ),
  builder: builder,
);

/// A sheet built like the app's own screens: the title on the band, and a page
/// that rises over it.
class SheetFrame extends StatelessWidget {
  const SheetFrame({
    super.key,
    required this.leading,
    required this.title,
    required this.child,
    this.subtitle,
    this.subtitleLines,
    this.padding = const EdgeInsets.all(Space.xl),
  });

  /// Usually an [IconDot].
  final Widget leading;
  final String title;
  final String? subtitle;

  /// Cuts the subtitle short, for text the app didn't write.
  final int? subtitleLines;

  /// Around [child]. The keyboard and the phone's own bar are added to it.
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final onBand = context.chatColors.onBand;
    return Stack(
      children: [
        const Positioned(top: 24, right: 24, child: BandLeaves()),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: Space.md),
              decoration: ShapeDecoration(
                color: onBand.withValues(alpha: 0.4),
                shape: const StadiumBorder(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.xl,
                Space.xs,
                // Keeps clear of the leaves.
                76,
                20,
              ),
              child: Row(
                spacing: 14,
                children: [
                  PopIn(child: leading),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleLarge?.copyWith(
                              color: onBand,
                            ),
                          ),
                        ),
                        if (subtitle case final subtitle?)
                          Text(
                            subtitle,
                            maxLines: subtitleLines,
                            overflow: subtitleLines == null
                                ? null
                                : TextOverflow.ellipsis,
                            style: context.text.bodyMedium?.copyWith(
                              color: onBand.withValues(alpha: 0.78),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: _Rise(
                child: Material(
                  color: context.colors.surface,
                  clipBehavior: Clip.antiAlias,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(Corner.card),
                  ),
                  child: SingleChildScrollView(
                    padding:
                        padding +
                        EdgeInsets.only(
                          bottom:
                              MediaQuery.viewInsetsOf(context).bottom +
                              MediaQuery.paddingOf(context).bottom,
                        ),
                    child: SizedBox(width: double.infinity, child: child),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A question over the page: a picture across the edge of the band, and two
/// buttons. Pops true for [action].
class BrandDialog extends StatelessWidget {
  const BrandDialog({
    super.key,
    required this.art,
    required this.title,
    required this.body,
    required this.action,
    required this.cancel,
    this.isCareful = true,
  });

  /// Fills a circle of [artSize].
  final Widget art;
  final String title;
  final String body;
  final String action;
  final String cancel;

  /// Makes [action] red.
  final bool isCareful;

  static const artSize = 76.0;
  static const _ring = 6.0;
  static const _band = 72.0;

  @override
  Widget build(BuildContext context) {
    // Large words don't fit beside each other.
    final isLarge = MediaQuery.textScalerOf(context).scale(16) > 22;
    final buttons = [
      FilledButton.tonal(
        onPressed: () => Navigator.of(context).pop(false),
        child: Text(cancel),
      ),
      FilledButton(
        style: isCareful
            ? FilledButton.styleFrom(
                backgroundColor: context.colors.error,
                foregroundColor: context.colors.onError,
              )
            : null,
        onPressed: () => Navigator.of(context).pop(true),
        child: Text(action),
      ),
    ];
    return PopIn(
      from: 0.88,
      child: Dialog(
        backgroundColor: context.chatColors.band,
        clipBehavior: Clip.antiAlias,
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              const Positioned(top: 12, right: 24, child: BandLeaves()),
              Padding(
                padding: const EdgeInsets.only(top: _band),
                child: _Rise(
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(Corner.card),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(
                      Space.xl,
                      artSize / 2 + _ring + Space.md,
                      Space.xl,
                      Space.xl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: context.text.titleLarge,
                        ),
                        const SizedBox(height: Space.sm),
                        Text(
                          body,
                          textAlign: TextAlign.center,
                          style: context.text.bodyLarge?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: Space.xl),
                        if (isLarge)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: Space.md,
                            children: buttons.reversed.toList(),
                          )
                        else
                          Row(
                            spacing: Space.md,
                            children: [
                              for (final button in buttons)
                                Expanded(child: button),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: _band - artSize / 2 - _ring,
                child: PopIn(
                  delay: 140,
                  child: Container(
                    width: artSize + _ring * 2,
                    height: artSize + _ring * 2,
                    padding: const EdgeInsets.all(_ring),
                    decoration: BoxDecoration(
                      color: context.colors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: art,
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

/// Lays out rows of choices that settle in one after another.
class SheetChoices extends StatelessWidget {
  const SheetChoices({super.key, required this.children});

  static const padding = EdgeInsets.symmetric(vertical: Space.md);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, child) in children.indexed)
        SettleIn(index: index + 2, animates: true, child: child),
    ],
  );
}

/// Grows its child into place, with a slight turn.
class PopIn extends StatelessWidget {
  const PopIn({
    super.key,
    required this.child,
    this.delay = 0,
    this.from = 0.3,
  });

  final Widget child;

  /// In milliseconds.
  final int delay;
  final double from;

  @override
  Widget build(BuildContext context) {
    final total = delay + Motion.expressive.inMilliseconds;
    return TweenAnimationBuilder(
      tween: Tween(begin: from, end: 1.0),
      duration: Motion.of(context, Duration(milliseconds: total)),
      curve: Interval(delay / total, 1, curve: Motion.curve),
      child: child,
      builder: (_, scale, child) => Transform.rotate(
        angle: (scale - 1) * 0.6 * (from < 0.5 ? 1 : 0),
        child: Transform.scale(scale: scale, child: child),
      ),
    );
  }
}

/// The page coming up over the band, as it does when the app opens.
class _Rise extends StatelessWidget {
  const _Rise({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: 1.0, end: 0.0),
    duration: Motion.of(context, const Duration(milliseconds: 560)),
    curve: Motion.curve,
    child: child,
    builder: (_, left, child) =>
        Transform.translate(offset: Offset(0, 56 * left), child: child),
  );
}

/// The logo's two halves, unfolding in the corner of a band.
class BandLeaves extends StatelessWidget {
  const BandLeaves({super.key});

  static const _upper = BorderRadius.only(
    topLeft: Radius.circular(13),
    topRight: Radius.circular(6.5),
    bottomRight: Radius.circular(17),
  );
  static const _lower = BorderRadius.only(
    topRight: Radius.circular(17),
    bottomRight: Radius.circular(6.5),
    bottomLeft: Radius.circular(13),
  );

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Motion.of(context, const Duration(milliseconds: 1000)),
      builder: (_, progress, _) => Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 5,
        children: [
          for (final (index, (color, shape)) in const [
            (AppColors.coral, _upper),
            (AppColors.sun, _lower),
          ].indexed)
            Transform(
              // Hinged where the two meet the logo's line.
              alignment: index == 0 ? Alignment.bottomLeft : Alignment.topLeft,
              transform: _unfold(
                Interval(
                  0.2 + index * 0.15,
                  0.8 + index * 0.2,
                  curve: Motion.curve,
                ).transform(progress),
                index == 0 ? 1 : -1,
              ),
              child: Container(
                width: 30,
                height: 23,
                decoration: BoxDecoration(color: color, borderRadius: shape),
              ),
            ),
        ],
      ),
    );
  }

  static Matrix4 _unfold(double open, int direction) => Matrix4.identity()
    ..rotateZ((1 - open) * 0.9 * direction)
    ..scaleByDouble(open, open, 1, 1);
}
