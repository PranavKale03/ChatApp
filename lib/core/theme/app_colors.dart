import 'package:material_ui/material_ui.dart';

/// Every colour in the app comes from here, as a light and a dark set.
abstract final class AppColors {
  /// The logo's colours, the same in both themes.
  static const plum = Color(0xFF321B47);
  static const coral = Color(0xFFF47C6E);
  static const sun = Color(0xFFF7BC45);

  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF6C47A6),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE9E9EC),
    onPrimaryContainer: Color(0xFF5B3A94),
    secondary: Color(0xFF5F5F66),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE9E9EC),
    onSecondaryContainer: Color(0xFF1C1C1E),
    tertiary: Color(0xFFC4453B),
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFB3404A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFBE1E1),
    onErrorContainer: Color(0xFF71242C),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1C1C1E),
    onSurfaceVariant: Color(0xFF5F5F66),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF7F7F8),
    surfaceContainer: Color(0xFFF0F0F2),
    surfaceContainerHigh: Color(0xFFE9E9EC),
    surfaceContainerHighest: Color(0xFFE0E0E3),
    outline: Color(0xFF85858A),
    outlineVariant: Color(0xFFE2E2E5),
    inverseSurface: Color(0xFF2A2A2C),
    onInverseSurface: Color(0xFFF7F7F8),
    inversePrimary: Color(0xFFCBB0F2),
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFCBB0F2),
    onPrimary: Color(0xFF36205A),
    primaryContainer: Color(0xFF3A3A3D),
    onPrimaryContainer: Color(0xFFFFFFFF),
    secondary: Color(0xFFC9BAD9),
    onSecondary: Color(0xFF32263F),
    secondaryContainer: Color(0xFF2A2A2D),
    onSecondaryContainer: Color(0xFFEDEDEF),
    tertiary: Color(0xFFFF9C8E),
    onTertiary: Color(0xFF4A1712),
    error: Color(0xFFF0A5A5),
    onError: Color(0xFF4A1A1D),
    errorContainer: Color(0xFF57292C),
    onErrorContainer: Color(0xFFF8DCDC),
    surface: Color(0xFF0B0B0C),
    onSurface: Color(0xFFF2F2F3),
    onSurfaceVariant: Color(0xFFA9A9AE),
    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF161617),
    surfaceContainer: Color(0xFF1C1C1E),
    surfaceContainerHigh: Color(0xFF262628),
    surfaceContainerHighest: Color(0xFF313134),
    outline: Color(0xFF85858A),
    outlineVariant: Color(0xFF2C2C2F),
    inverseSurface: Color(0xFFE9E9EB),
    onInverseSurface: Color(0xFF1C1C1E),
    inversePrimary: Color(0xFF6C47A6),
  );
}

/// A pale fill with a deeper shade of the same hue on top.
typedef Tint = ({Color fill, Color ink});

/// Colours for this app that Material's scheme has no role for.
class ChatColors extends ThemeExtension<ChatColors> {
  const ChatColors({
    required this.band,
    required this.onBand,
    required this.mine,
    required this.onMine,
    required this.read,
    required this.theirs,
    required this.onTheirs,
    required this.online,
    required this.coral,
    required this.sun,
    required this.mint,
    required this.lilac,
    required this.wallpapers,
  });

  static const light = ChatColors(
    band: AppColors.plum,
    onBand: Color(0xFFFFFFFF),
    mine: Color(0xFF6C47A6),
    onMine: Color(0xFFFFFFFF),
    read: Color(0xFFB9E6D2),
    theirs: Color(0xFFF0F0F2),
    onTheirs: Color(0xFF1C1C1E),
    online: Color(0xFF2FA57C),
    coral: (fill: Color(0xFFFFCDC4), ink: Color(0xFF8F372E)),
    sun: (fill: Color(0xFFFFDF9C), ink: Color(0xFF74500A)),
    mint: (fill: Color(0xFFB9E6D2), ink: Color(0xFF1B6146)),
    lilac: (fill: Color(0xFFD9CAF8), ink: Color(0xFF563A8C)),
    wallpapers: [
      Color(0xFFFFFFFF),
      Color(0xFFDCEAE2),
      Color(0xFFDDE6F0),
      Color(0xFFF3E2D8),
      Color(0xFFF1DDE3),
      Color(0xFFD8E8EB),
    ],
  );

  static const dark = ChatColors(
    band: Color(0xFF1C1C1E),
    onBand: Color(0xFFFFFFFF),
    mine: Color(0xFF5C3F8F),
    onMine: Color(0xFFFFFFFF),
    read: Color(0xFFB9E6D2),
    theirs: Color(0xFF262628),
    onTheirs: Color(0xFFF2F2F3),
    online: Color(0xFF6BD0A8),
    coral: (fill: Color(0xFF5A302C), ink: Color(0xFFFFC4BB)),
    sun: (fill: Color(0xFF4F3C14), ink: Color(0xFFFBD98C)),
    mint: (fill: Color(0xFF20493A), ink: Color(0xFFACE5CB)),
    lilac: (fill: Color(0xFF453563), ink: Color(0xFFDACBF9)),
    wallpapers: [
      Color(0xFF0B0B0C),
      Color(0xFF0C1310),
      Color(0xFF0C1016),
      Color(0xFF15100D),
      Color(0xFF150E11),
      Color(0xFF0B1214),
    ],
  );

  /// The strip behind every screen's title.
  final Color band;
  final Color onBand;
  final Color mine;
  final Color onMine;

  /// The ticks on your own message once it has been read.
  final Color read;
  final Color theirs;
  final Color onTheirs;
  final Color online;
  final Tint coral;
  final Tint sun;
  final Tint mint;
  final Tint lilac;

  /// The first entry is the default conversation background.
  final List<Color> wallpapers;

  @override
  ChatColors copyWith() => this;

  @override
  ChatColors lerp(ChatColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension ThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
  ChatColors get chatColors => Theme.of(this).extension<ChatColors>()!;
}
