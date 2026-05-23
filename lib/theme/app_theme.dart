import 'package:flutter/material.dart';

class PetPalColors {
  static const navy = Color(0xFF0A376B);
  static const teal = Color(0xFF17B3AA);
  static const aqua = Color(0xFF7DE0D6);
  static const orange = Color(0xFFFFB547);
  static const cream = Color(0xFFF7F9FC);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1B2A41);
}

ThemeData buildPetPalTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: PetPalColors.navy,
    brightness: Brightness.light,
  ).copyWith(
    primary: PetPalColors.navy,
    onPrimary: Colors.white,
    secondary: PetPalColors.teal,
    onSecondary: Colors.white,
    tertiary: PetPalColors.orange,
    onTertiary: PetPalColors.navy,
    surface: PetPalColors.surface,
    onSurface: PetPalColors.ink,
    surfaceContainerHighest: const Color(0xFFEAF6F5),
    onSurfaceVariant: const Color(0xFF42627A),
    outline: const Color(0xFFB9C9D9),
    inverseSurface: PetPalColors.ink,
    onInverseSurface: Colors.white,
    inversePrimary: PetPalColors.aqua,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: PetPalColors.cream,
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      backgroundColor: Colors.transparent,
      foregroundColor: PetPalColors.navy,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: PetPalColors.navy,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: PetPalColors.navy,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: PetPalColors.navy,
        side: const BorderSide(color: Color(0xFFB9C9D9)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: Color(0xFFE0EAF2)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20),
        borderSide: const BorderSide(color: PetPalColors.teal, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: PetPalColors.navy,
      unselectedItemColor: Color(0xFF6E8196),
      type: BottomNavigationBarType.fixed,
      elevation: 10,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFEAF6F5),
      labelStyle: const TextStyle(color: PetPalColors.navy),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      side: BorderSide.none,
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: PetPalColors.navy,
      unselectedLabelColor: Color(0xFF6E8196),
      indicatorColor: PetPalColors.teal,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: PetPalColors.navy,
      contentTextStyle: TextStyle(color: Colors.white),
      behavior: SnackBarBehavior.floating,
    ),
  );
}
