import 'package:flutter/services.dart';
import 'package:kinline/core/theme/app_colors.dart';
import 'package:kinline/core/theme/app_theme.dart';
import 'package:kinline/core/widgets/app_logo.dart';
import 'package:material_ui/material_ui.dart';

/// Carries on from the phone's launch screen: the logo makes room for the name,
/// then the app rises over it like a sheet.
class Opening extends StatefulWidget {
  const Opening({
    super.key,
    required this.isReady,
    required this.onReveal,
    required this.child,
  });

  /// The app stays hidden until this is true, however long that takes.
  final bool isReady;

  /// Called as the app starts to rise, when its own entrances may begin.
  final VoidCallback onReveal;
  final Widget child;

  @override
  State<Opening> createState() => _OpeningState();
}

class _OpeningState extends State<Opening> with TickerProviderStateMixin {
  /// The logo's size on the launch screen, so the two line up.
  static const _launchLogo = 123.0;

  late final _name = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..addStatusListener((_) => _maybeReveal());
  late final _rise = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 560),
  )..addStatusListener((_) => setState(() {}));

  // The name settles, then stays a moment to be read.
  late final _settle = CurvedAnimation(
    parent: _name,
    curve: const Interval(0.05, 0.65, curve: Curves.easeInOutCubicEmphasized),
  );
  bool _isRevealed = false;

  @override
  void initState() {
    super.initState();
    // Starting a frame late skips the slow first one.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _name.value = 1;
      } else {
        _name.forward();
      }
    });
  }

  @override
  void didUpdateWidget(Opening old) {
    super.didUpdateWidget(old);
    if (widget.isReady && !_isRevealed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeReveal());
    }
  }

  void _maybeReveal() {
    if (!mounted || _isRevealed || !widget.isReady || !_name.isCompleted) {
      return;
    }
    _isRevealed = true;
    widget.onReveal();
    if (MediaQuery.disableAnimationsOf(context)) {
      _rise.value = 1;
    } else {
      _rise.forward();
    }
  }

  @override
  void dispose() {
    _settle.dispose();
    _name.dispose();
    _rise.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDone = _rise.isCompleted;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          if (!isDone) Positioned.fill(child: _buildBrand(context)),
          Positioned.fill(
            key: const ValueKey('app'),
            child: AnimatedBuilder(
              animation: _rise,
              child: widget.child,
              builder: (context, child) {
                final left = 1 - Curves.easeOutQuart.transform(_rise.value);
                return FractionalTranslation(
                  translation: Offset(0, left),
                  child: ClipRRect(
                    clipBehavior: isDone ? Clip.none : Clip.antiAlias,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(Corner.sheet * left),
                    ),
                    child: child,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrand(BuildContext context) {
    // Follows the phone, as the launch screen does, not the theme chosen here.
    final isDark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: ColoredBox(
        color: (isDark ? ChatColors.dark : ChatColors.light).band,
        child: AnimatedBuilder(
          animation: Listenable.merge([_settle, _rise]),
          builder: (context, _) {
            final settled = _settle.value;
            return FractionalTranslation(
              // Pushed up a little by the sheet that covers it.
              translation: Offset(0, -0.12 * _rise.value),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppLogo(
                    size: _launchLogo + (60 - _launchLogo) * settled,
                    onPlum: true,
                  ),
                  ExcludeSemantics(
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: settled,
                        child: Opacity(
                          opacity: settled,
                          child: const Padding(
                            padding: EdgeInsets.only(left: Space.lg),
                            child: Text(
                              'Kinline',
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                fontFamily: 'Figtree',
                                fontSize: 46,
                                height: 1.2,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -1.4,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
