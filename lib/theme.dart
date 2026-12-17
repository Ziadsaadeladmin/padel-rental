import 'package:flutter/material.dart';

abstract final class AppColors {
  static const cobalt = Color(0xFF3F6ADD);

  /// Darker cobalt for small text on pale blue, where cobalt is too light.
  static const cobaltDeep = Color(0xFF2848A8);
  static const gold = Color(0xFFFFC83D);
  static const ink = Color(0xFF161B2E);
  static const muted = Color(0xFF5B6480);
  static const canvas = Color(0xFFF4F6FB);
  static const tint = Color(0xFFE8EEFD);
  static const line = Color(0xFFDFE5F2);
  static const bone = Color(0xFFE1E7F3);
  static const success = Color(0xFF0B6B3A);
  static const successTint = Color(0xFFDDF5E7);
  static const danger = Color(0xFFB3261E);
  static const dangerTint = Color(0xFFFCE6E4);
}

/// Wide, heavy headline style. Pair with [Headline] so text is capitalised.
TextStyle displayStyle(double size, {Color color = AppColors.cobalt}) =>
    TextStyle(
      fontFamily: 'Archivo',
      fontSize: size,
      height: 1.1,
      color: color,
      fontWeight: FontWeight.w800,
      fontVariations: const [
        FontVariation('wght', 800),
        FontVariation('wdth', 125),
      ],
    );

TextStyle _body(double size, double weight, {Color color = AppColors.ink}) =>
    TextStyle(
      fontFamily: 'Figtree',
      fontSize: size,
      height: 1.35,
      color: color,
      fontWeight: weight >= 600 ? FontWeight.w600 : FontWeight.w400,
      fontVariations: [FontVariation('wght', weight)],
    );

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.cobalt).copyWith(
    primary: AppColors.cobalt,
    onPrimary: Colors.white,
    primaryContainer: AppColors.tint,
    onPrimaryContainer: AppColors.cobaltDeep,
    tertiary: AppColors.gold,
    onTertiary: AppColors.ink,
    error: AppColors.danger,
    surface: Colors.white,
    onSurface: AppColors.ink,
    onSurfaceVariant: AppColors.muted,
    outline: AppColors.muted,
    outlineVariant: AppColors.line,
  );
  final text = TextTheme(
    headlineSmall: _body(22, 700),
    titleLarge: _body(20, 700),
    titleMedium: _body(16, 700),
    titleSmall: _body(14, 700),
    bodyLarge: _body(16, 500),
    bodyMedium: _body(14, 500),
    bodySmall: _body(13, 500, color: AppColors.muted),
    labelLarge: _body(14, 700),
    labelMedium: _body(12, 600),
    labelSmall: _body(11, 600),
  );
  const radius = BorderRadius.all(Radius.circular(12));
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: color, width: width),
      );
  return ThemeData(
    colorScheme: scheme,
    textTheme: text,
    fontFamily: 'Figtree',
    scaffoldBackgroundColor: AppColors.canvas,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.cobalt,
      selectionColor: Color(0x553F6ADD),
      selectionHandleColor: AppColors.cobalt,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.cobalt,
      titleTextStyle: displayStyle(18),
      centerTitle: false,
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      labelStyle: _body(15, 500, color: AppColors.muted),
      hintStyle: _body(15, 500, color: AppColors.muted),
      border: border(AppColors.line),
      enabledBorder: border(AppColors.line),
      focusedBorder: border(AppColors.cobalt, 2),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: const RoundedRectangleBorder(borderRadius: radius),
        textStyle: displayStyle(13),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.cobaltDeep,
        textStyle: _body(14, 700),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: AppColors.ink),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.cobalt,
      foregroundColor: Colors.white,
      extendedTextStyle: displayStyle(13),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.tint,
      height: 68,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.cobalt
              : AppColors.muted,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => _body(
          12,
          states.contains(WidgetState.selected) ? 700 : 500,
          color: states.contains(WidgetState.selected)
              ? AppColors.cobaltDeep
              : AppColors.muted,
        ),
      ),
    ),
    badgeTheme: const BadgeThemeData(
      backgroundColor: AppColors.gold,
      textColor: AppColors.ink,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    datePickerTheme: const DatePickerThemeData(backgroundColor: Colors.white),
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: Colors.white),
    dividerTheme: const DividerThemeData(color: AppColors.line, space: 1),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.ink,
      contentTextStyle: _body(14, 600, color: Colors.white),
      shape: const RoundedRectangleBorder(borderRadius: radius),
    ),
  );
}
