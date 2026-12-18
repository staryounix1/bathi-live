import 'package:flutter/material.dart';

abstract final class AppPalette {
  static const primary = Color(0xFF2F6FED);
  static const primaryHover = Color(0xFF245FCF);
  static const primaryContainer = Color(0xFFEAF1FF);
  static const secondary = Color(0xFF0F9F8F);

  static const background = Color(0xFFF5F7FA);
  static const sidebar = Color(0xFFF1F4F8);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFF8FAFC);
  static const surfaceStrong = Color(0xFFEEF2F6);

  static const textPrimary = Color(0xFF172033);
  static const textSecondary = Color(0xFF647084);
  static const border = Color(0xFFE2E7EE);
  static const divider = Color(0xFFEDF0F4);
  static const error = Color(0xFFE5484D);
}

abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppPalette.primary,
      brightness: Brightness.light,
      primary: AppPalette.primary,
      onPrimary: Colors.white,
      primaryContainer: AppPalette.primaryContainer,
      onPrimaryContainer: const Color(0xFF173A75),
      secondary: AppPalette.secondary,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFDDF6F1),
      onSecondaryContainer: const Color(0xFF075E55),
      error: AppPalette.error,
      onError: Colors.white,
      surface: AppPalette.surface,
      onSurface: AppPalette.textPrimary,
      surfaceDim: AppPalette.background,
      surfaceBright: AppPalette.surface,
      surfaceContainerLowest: AppPalette.surface,
      surfaceContainerLow: AppPalette.surfaceSubtle,
      surfaceContainer: AppPalette.surfaceStrong,
      surfaceContainerHigh: const Color(0xFFE9EDF3),
      surfaceContainerHighest: const Color(0xFFE3E8EF),
      onSurfaceVariant: AppPalette.textSecondary,
      outline: const Color(0xFFB8C1CE),
      outlineVariant: AppPalette.border,
      surfaceTint: Colors.transparent,
    );

    final baseTextTheme = ThemeData.light().textTheme.apply(
      bodyColor: AppPalette.textPrimary,
      displayColor: AppPalette.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppPalette.background,
      canvasColor: AppPalette.surface,
      dividerColor: AppPalette.divider,
      splashColor: AppPalette.primary.withAlpha(18),
      highlightColor: AppPalette.primary.withAlpha(10),
      hoverColor: AppPalette.primary.withAlpha(12),
      textTheme: baseTextTheme.copyWith(
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.2,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(height: 1.35),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.surface,
        foregroundColor: AppPalette.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        iconTheme: IconThemeData(color: AppPalette.textPrimary, size: 21),
        actionsIconTheme: IconThemeData(
          color: AppPalette.textSecondary,
          size: 21,
        ),
        titleTextStyle: TextStyle(
          color: AppPalette.textPrimary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppPalette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppPalette.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppPalette.divider,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.surface,
        isDense: true,
        hintStyle: const TextStyle(color: AppPalette.textSecondary),
        labelStyle: const TextStyle(color: AppPalette.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: AppPalette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: AppPalette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: AppPalette.primary, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppPalette.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: const Color(0xFFD7DDE6),
          disabledForegroundColor: const Color(0xFF8993A3),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppPalette.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.primary,
          side: const BorderSide(color: AppPalette.border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppPalette.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppPalette.surface,
        selectedItemColor: AppPalette.primary,
        unselectedItemColor: AppPalette.textSecondary,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(fontSize: 12),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: AppPalette.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppPalette.primaryContainer,
        elevation: 0,
        height: 64,
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppPalette.surface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppPalette.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xFF273142),
        contentTextStyle: const TextStyle(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppPalette.textSecondary,
        textColor: AppPalette.textPrimary,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppPalette.primary,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? Colors.white
              : const Color(0xFF8993A3);
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? AppPalette.primary
              : const Color(0xFFD7DDE6);
        }),
      ),
    );
  }
}
