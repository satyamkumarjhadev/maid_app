import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Option 1: Fresh & Clean (Teal & Mint)
  static const Color primaryTeal = Color(0xFF008080);
  static const Color primaryTealDark = Color(0xFF006666);
  static const Color secondaryMint = Color(0xFFE0F2F1);
  static const Color accentOrange = Color(0xFFFF8C00);
  
  static const Color inkText = Color(0xFF2B3A32);
  static const Color inkSoft = Color(0xFF5B685F);
  static const Color backgroundFresh = Color(0xFFF9FCFB);
  static const Color surfaceFresh = Color(0xFFF0F7F6);
  static const Color borderDivider = Color(0xFFE0EAE9);
  
  static const Color goldRating = Color(0xFFC9A24B);
  static const Color goldTint = Color(0xFFF4EAD2);
  static const Color successGood = Color(0xFF3E7D52);

  // Maintain compatibility with existing code by mapping old names to new ones
  static const Color primaryClay = primaryTeal;
  static const Color primaryDark = primaryTealDark;
  static const Color primaryTint = secondaryMint;
  static const Color backgroundLinen = backgroundFresh;
  static const Color surfaceLinen2 = surfaceFresh;

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.light(
        primary: primaryTeal,
        onPrimary: Colors.white,
        secondary: accentOrange,
        surface: Colors.white,
        onSurface: inkText,
        outline: borderDivider,
      ),
      scaffoldBackgroundColor: backgroundFresh,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: inkText),
        titleTextStyle: TextStyle(color: inkText, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: GoogleFonts.fraunces(
          fontWeight: FontWeight.w700,
          color: inkText,
          fontSize: 32,
        ),
        headlineMedium: GoogleFonts.fraunces(
          fontWeight: FontWeight.w600,
          color: inkText,
          fontSize: 24,
        ),
        titleLarge: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          color: inkText,
          fontSize: 18,
        ),
        bodyLarge: GoogleFonts.inter(
          color: inkText,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: GoogleFonts.inter(
          color: inkSoft,
          fontSize: 14,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: Colors.black.withAlpha(20),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryTeal,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 58),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: GoogleFonts.inter(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
