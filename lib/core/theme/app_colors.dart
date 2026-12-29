import 'package:material_ui/material_ui.dart';

/// Every colour in the app comes from here, as a light and a dark set.
abstract final class AppColors {
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF4A6CB0),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFDDE7FA),
    onPrimaryContainer: Color(0xFF27426F),
    secondary: Color(0xFF55698C),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE6EDFA),
    onSecondaryContainer: Color(0xFF2F4468),
    error: Color(0xFFA8464A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF8E2E2),
    onErrorContainer: Color(0xFF6E2A2E),
    surface: Color(0xFFFBFCFE),
    onSurface: Color(0xFF202B3E),
    onSurfaceVariant: Color(0xFF59667C),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F7FB),
    surfaceContainer: Color(0xFFEFF3F9),
    surfaceContainerHigh: Color(0xFFE9EEF6),
    surfaceContainerHighest: Color(0xFFE2E8F2),
    outline: Color(0xFF7B889D),
    outlineVariant: Color(0xFFDCE3EE),
    inverseSurface: Color(0xFF2C3850),
    onInverseSurface: Color(0xFFF2F5FA),
    inversePrimary: Color(0xFFABC2EE),
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFA6BEEC),
    onPrimary: Color(0xFF182A4A),
    primaryContainer: Color(0xFF30456C),
    onPrimaryContainer: Color(0xFFDDE7FA),
    secondary: Color(0xFFB3C1D9),
    onSecondary: Color(0xFF1F2C44),
    secondaryContainer: Color(0xFF28364F),
    onSecondaryContainer: Color(0xFFD6E1F5),
    error: Color(0xFFE9A6A6),
    onError: Color(0xFF4A1A1D),
    errorContainer: Color(0xFF57292C),
    onErrorContainer: Color(0xFFF8DCDC),
    surface: Color(0xFF141A24),
    onSurface: Color(0xFFE3E9F2),
    onSurfaceVariant: Color(0xFFA3AFC2),
    surfaceContainerLowest: Color(0xFF10151E),
    surfaceContainerLow: Color(0xFF19202C),
    surfaceContainer: Color(0xFF1E2633),
    surfaceContainerHigh: Color(0xFF253040),
    surfaceContainerHighest: Color(0xFF2E3A4C),
    outline: Color(0xFF7F8CA2),
    outlineVariant: Color(0xFF2D3849),
    inverseSurface: Color(0xFFDFE6F1),
    onInverseSurface: Color(0xFF202B3E),
    inversePrimary: Color(0xFF4A6CB0),
  );
}

/// A pale fill with a deeper shade of the same hue on top.
typedef Tint = ({Color fill, Color ink});

/// Colours for chat that Material's scheme has no role for.
class ChatColors extends ThemeExtension<ChatColors> {
  const ChatColors({
    required this.mine,
    required this.onMine,
    required this.theirs,
    required this.onTheirs,
    required this.online,
    required this.avatars,
    required this.wallpapers,
  });

  static const light = ChatColors(
    mine: Color(0xFFD9E5FB),
    onMine: Color(0xFF22365A),
    theirs: Color(0xFFFFFFFF),
    onTheirs: Color(0xFF202B3E),
    online: Color(0xFF4F9B7C),
    avatars: [
      (fill: Color(0xFFDDE7FA), ink: Color(0xFF3A5891)),
      (fill: Color(0xFFDCEFE6), ink: Color(0xFF2F6B53)),
      (fill: Color(0xFFE9E3F7), ink: Color(0xFF61509A)),
      (fill: Color(0xFFFBE6DC), ink: Color(0xFF8F4F33)),
      (fill: Color(0xFFF8E1E8), ink: Color(0xFF914560)),
      (fill: Color(0xFFD9EEF2), ink: Color(0xFF27687A)),
    ],
    wallpapers: [
      Color(0xFFF0F4FA),
      Color(0xFFEAF4EF),
      Color(0xFFF1EDF9),
      Color(0xFFFBF0EA),
      Color(0xFFFAEDF1),
      Color(0xFFE8F3F5),
    ],
  );

  static const dark = ChatColors(
    mine: Color(0xFF30456C),
    onMine: Color(0xFFE4ECFB),
    theirs: Color(0xFF253040),
    onTheirs: Color(0xFFE3E9F2),
    online: Color(0xFF7CC5A6),
    avatars: [
      (fill: Color(0xFF2C3D5E), ink: Color(0xFFBCD0F5)),
      (fill: Color(0xFF274539), ink: Color(0xFFADDCC7)),
      (fill: Color(0xFF3B3456), ink: Color(0xFFD2C6F3)),
      (fill: Color(0xFF4E352A), ink: Color(0xFFF2C6B0)),
      (fill: Color(0xFF4B2F39), ink: Color(0xFFF0BFCE)),
      (fill: Color(0xFF24424A), ink: Color(0xFFAEDAE4)),
    ],
    wallpapers: [
      Color(0xFF10151E),
      Color(0xFF111A17),
      Color(0xFF17141F),
      Color(0xFF1C1613),
      Color(0xFF1C1418),
      Color(0xFF10191C),
    ],
  );

  final Color mine;
  final Color onMine;
  final Color theirs;
  final Color onTheirs;
  final Color online;
  final List<Tint> avatars;

  /// The first entry is the default conversation background.
  final List<Color> wallpapers;

  /// A person keeps the same tint everywhere.
  Tint avatarFor(String id) =>
      avatars[id.codeUnits.fold(0, (sum, unit) => sum + unit) % avatars.length];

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
