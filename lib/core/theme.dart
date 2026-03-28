import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// ─────────────────────────────────────────────
// CAVA Design System – Colors & Theme
// ─────────────────────────────────────────────

class AppColors {
  AppColors._();

  // Backgrounds
  static const black = Color(0xFF121212);
  static const black2 = Color(0xFF1C1C1E);
  static const black3 = Color(0xFF2A2A2C);

  // Brand
  static const hotPink = Color(0xFFFF69B4);
  static const lightPink = Color(0xFFFFB6C1);
  static const deepPink = Color(0xFFCC3D8A);

  // Text
  static const white = Colors.white;
  static const gray = Color(0xFFE0E0E0);
  static const muted = Color(0xFF555555);

  // Gradients
  static const gradient = LinearGradient(
    colors: [hotPink, lightPink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientVertical = LinearGradient(
    colors: [hotPink, deepPink],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const gradientRadial = RadialGradient(
    colors: [Color(0x33FF69B4), Colors.transparent],
    radius: 0.8,
  );

  // Semantic
  static const success = Color(0xFF4CAF50);
  static const warning = Color(0xFFFF9800);
  static const error = Color(0xFFF44336);

  // Tracker colors
  static const periodGrad = LinearGradient(colors: [hotPink, lightPink]);
  static const moodGrad = LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)]);
  static const waterGrad = LinearGradient(colors: [Color(0xFF00BFFF), Color(0xFF1E90FF)]);
  static const sleepGrad = LinearGradient(colors: [Color(0xFF9370DB), Color(0xFF483D8B)]);
  static const skinGrad = LinearGradient(colors: [Color(0xFF98FB98), Color(0xFF00CED1)]);
  static const caloriesGrad = LinearGradient(colors: [Color(0xFFFF6347), Color(0xFFFF4500)]);
}

class AppTheme {
  AppTheme._();

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.black,
    primaryColor: AppColors.hotPink,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.hotPink,
      secondary: AppColors.lightPink,
      surface: AppColors.black2,
      background: AppColors.black,
      onPrimary: Colors.white,
      onSurface: Colors.white,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).copyWith(
      displayLarge: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w800, color: Colors.white),
      displayMedium: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w700, color: Colors.white),
      headlineMedium: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w700, color: Colors.white),
      titleLarge: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
      bodyLarge: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.gray),
      bodyMedium: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.gray),
      labelLarge: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.lightPink, letterSpacing: 0.8),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.black,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      iconTheme: IconThemeData(color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.hotPink,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
        elevation: 0,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.black2,
      hintStyle: const TextStyle(color: AppColors.muted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.hotPink.withOpacity(0.4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.hotPink.withOpacity(0.4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.hotPink),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    cardTheme: CardTheme(
      color: AppColors.black2,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: AppColors.hotPink.withOpacity(0.2)),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.black2,
      selectedItemColor: AppColors.hotPink,
      unselectedItemColor: AppColors.muted,
    ),
  );
}
