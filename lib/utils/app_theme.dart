import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Brand Colors
  static const Color primaryGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFF66BB6A);
  static const Color accentAmber = Color(0xFFFFB300);
  static const Color darkBrown = Color(0xFF3E2723);
  static const Color softCream = Color(0xFFF9F6F0);
  static const Color leafGreen = Color(0xFF43A047);
  static const Color dangerRed = Color(0xFFD32F2F);
  static const Color skyBlue = Color(0xFF0288D1);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        primary: primaryGreen,
        secondary: accentAmber,
        surface: softCream,
        background: softCream,
        error: dangerRed,
      ),
      textTheme: GoogleFonts.nunitoTextTheme().copyWith(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: darkBrown,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: darkBrown,
        ),
        headlineMedium: GoogleFonts.nunito(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: darkBrown,
        ),
        bodyLarge: GoogleFonts.nunito(fontSize: 16, color: Colors.black87),
        bodyMedium: GoogleFonts.nunito(fontSize: 14, color: Colors.black87),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        titleTextStyle: GoogleFonts.playfairDisplay(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGreen),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGreen, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
        labelStyle: GoogleFonts.nunito(color: primaryGreen),
      ),
      cardTheme: CardThemeData(
  color: Colors.white,
  elevation: 3,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(16),
  ),
  shadowColor: primaryGreen.withOpacity(0.15),
),
      chipTheme: ChipThemeData(
        backgroundColor: lightGreen.withOpacity(0.15),
        labelStyle: GoogleFonts.nunito(
          color: primaryGreen,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: lightGreen),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryGreen,
        brightness: Brightness.dark,
        primary: lightGreen,
        secondary: accentAmber,
        surface: const Color(0xFF1B2419),
        background: const Color(0xFF121812),
      ),
      textTheme: GoogleFonts.nunitoTextTheme(ThemeData.dark().textTheme),
    );
  }

  // Insect type colors
  static Color getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'beetle':
        return const Color(0xFF6D4C41);
      case 'butterfly':
        return const Color(0xFFE91E63);
      case 'bee':
        return const Color(0xFFFFB300);
      case 'ant':
        return const Color(0xFF795548);
      case 'dragonfly':
        return const Color(0xFF00BCD4);
      case 'moth':
        return const Color(0xFF9C27B0);
      case 'grasshopper':
        return const Color(0xFF8BC34A);
      case 'fly':
        return const Color(0xFF607D8B);
      case 'pest':
        return const Color(0xFFD32F2F);
      case 'beneficial':
        return const Color(0xFF2E7D32);
      default:
        return const Color(0xFF546E7A);
    }
  }
}
