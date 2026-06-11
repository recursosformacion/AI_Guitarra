import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ObsidianTheme {
  static const Color background = Color(0xFF131313);
  static const Color surface = Color(0xFF1C1B1B);
  static const Color surfaceElevated = Color(0xFF201F1F);
  static const Color surfaceContainerLowest = Color(0xFF0E0E0E);
  static const Color primary = Color(0xFF2196F3); // Electric Blue primary accent
  static const Color primaryLight = Color(0xFF9ECAFF);
  static const Color success = Color(0xFF7DFFA2); // Neon Green for in-tune
  static const Color successContainer = Color(0xFF05E777);
  static const Color warning = Color(0xFFFABD00); // Amber for out-of-tune/warning
  static const Color error = Color(0xFFFFB4AB);
  static const Color textOnSurface = Color(0xFFE5E2E1);
  static const Color textSecondary = Color(0xFFBFC7D4);
  static const Color outline = Color(0xFF89919D);
  static const Color outlineVariant = Color(0xFF404752);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        surface: surface,
        primary: primary,
        secondary: success,
        tertiary: warning,
        error: error,
        onSurface: textOnSurface,
      ),
      textTheme: TextTheme(
        // displayLarge used for the big note indicator (e.g. "C", "Mi")
        displayLarge: GoogleFonts.inter(
          fontSize: 84,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.04,
          height: 1.0,
        ),
        headlineLarge: GoogleFonts.inter(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: textOnSurface,
        ),
        headlineMedium: GoogleFonts.inter(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: textOnSurface,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: textOnSurface,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textSecondary,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
          color: textOnSurface,
        ),
        labelSmall: GoogleFonts.jetBrainsMono(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
          color: textSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: const BorderSide(color: Color(0xFF2A2A2A), width: 1.0),
        ),
        margin: EdgeInsets.zero,
      ),
    );
  }
}
