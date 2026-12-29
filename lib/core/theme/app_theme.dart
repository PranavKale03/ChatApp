import 'package:kinline/core/theme/app_colors.dart';
import 'package:lucide_flutter/lucide_flutter.dart';
import 'package:material_ui/material_ui.dart';

abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 48.0;
}

abstract final class Corner {
  /// Half the height of a field or button, so one line makes a full pill.
  static const control = 28.0;
  static const card = 28.0;
  static const bubble = 22.0;
  static const sheet = 36.0;
}

abstract final class Motion {
  static const quick = Duration(milliseconds: 160);
  static const standard = Duration(milliseconds: 240);

  /// For the few movements meant to be noticed.
  static const expressive = Duration(milliseconds: 420);
  static const curve = Curves.easeOutQuart;

  /// Zero when the person has asked their phone to remove animations.
  static Duration of(BuildContext context, Duration duration) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
}

/// Forms and lists stop growing here on tablets.
const maxContentWidth = 640.0;

abstract final class AppTheme {
  static final light = _build(AppColors.light, ChatColors.light);
  static final dark = _build(AppColors.dark, ChatColors.dark);

  static ThemeData _build(ColorScheme colors, ChatColors chat) {
    final text = _textTheme(colors);
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Corner.control),
    );
    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(Corner.control),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      colorScheme: colors,
      fontFamily: 'Figtree',
      textTheme: text,
      scaffoldBackgroundColor: colors.surface,
      extensions: [chat],
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (context) => Icon(
          Theme.of(context).platform == TargetPlatform.iOS
              ? LucideIcons.chevronLeft
              : LucideIcons.arrowLeft,
        ),
        closeButtonIconBuilder: (_) => const Icon(LucideIcons.x),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: controlShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 56),
          shape: controlShape,
          textStyle: text.labelLarge,
          foregroundColor: colors.onSurface,
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: controlShape,
          textStyle: text.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        elevation: 6,
        highlightElevation: 2,
        shape: const CircleBorder(),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.xl,
          vertical: Space.lg,
        ),
        hintStyle: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        labelStyle: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        errorMaxLines: 3,
        border: inputBorder(colors.outlineVariant),
        enabledBorder: inputBorder(colors.outlineVariant),
        focusedBorder: inputBorder(colors.primary, 1.5),
        errorBorder: inputBorder(colors.error),
        focusedErrorBorder: inputBorder(colors.error, 1.5),
      ),
      navigationBarTheme: NavigationBarThemeData(
        // Lighter than the page in both themes, so the bar reads as raised.
        backgroundColor: colors.brightness == Brightness.dark
            ? colors.surfaceContainerHigh
            : colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: colors.primaryContainer,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? colors.onPrimaryContainer
                : colors.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.onSurface
                : colors.onSurfaceVariant,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : null,
          ),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: colors.primary,
        textColor: colors.onPrimary,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colors.outline,
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(Corner.sheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyLarge,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Corner.bubble),
        ),
        textStyle: text.bodyLarge,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: colors.onInverseSurface,
        ),
        shape: controlShape,
      ),
      dividerTheme: DividerThemeData(color: colors.outlineVariant, space: 1),
    );
  }

  static TextTheme _textTheme(ColorScheme colors) {
    TextStyle style(
      double size,
      FontWeight weight,
      double height, [
      double spacing = 0,
    ]) => TextStyle(
      fontFamily: 'Figtree',
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: spacing,
      color: colors.onSurface,
    );

    return TextTheme(
      headlineLarge: style(30, FontWeight.w700, 1.2, -0.6),
      headlineMedium: style(26, FontWeight.w700, 1.2, -0.5),
      titleLarge: style(20, FontWeight.w600, 1.3, -0.2),
      titleMedium: style(17, FontWeight.w600, 1.3, -0.1),
      titleSmall: style(15, FontWeight.w600, 1.35),
      bodyLarge: style(16, FontWeight.w400, 1.4),
      bodyMedium: style(15, FontWeight.w400, 1.4),
      bodySmall: style(13, FontWeight.w400, 1.35),
      labelLarge: style(16, FontWeight.w600, 1.2),
      labelMedium: style(13, FontWeight.w600, 1.2),
      labelSmall: style(12, FontWeight.w500, 1.2),
    );
  }
}
