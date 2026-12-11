import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class SerawaiColors {
  static const navy = Color(0xFF0B1F5E);
  static const navyDark = Color(0xFF06153E);

  static const blue = Color(0xFF0A63C7);
  static const blueDark = Color(0xFF07469B);
  static const blueSoft = Color(0xFFE8F4FF);
  static const sky = Color(0xFFDDF2FF);

  static const gold = Color(0xFFF0B82D);
  static const goldDark = Color(0xFFB87900);
  static const goldSoft = Color(0xFFFFF2C9);

  static const purple = Color(0xFF5D45D5);
  static const purpleSoft = Color(0xFFEAE5FF);

  static const cream = Color(0xFFFFFBF3);
  static const surface = Color(0xFFFFFFFF);

  static const textMuted = Color(0xFF60708C);

  static const success = Color(0xFF188B57);
  static const warning = Color(0xFFF49B20);
  static const danger = Color(0xFFD94B45);
}

abstract final class SerawaiTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: SerawaiColors.blue,
        onPrimary: Colors.white,
        primaryContainer: SerawaiColors.blueSoft,
        onPrimaryContainer: SerawaiColors.navy,
        secondary: SerawaiColors.gold,
        onSecondary: SerawaiColors.navy,
        secondaryContainer: SerawaiColors.goldSoft,
        onSecondaryContainer: SerawaiColors.navy,
        tertiary: SerawaiColors.purple,
        onTertiary: Colors.white,
        surface: SerawaiColors.cream,
        onSurface: SerawaiColors.navy,
        error: SerawaiColors.danger,
        outline: Color(0xFFCBD8E8),
        outlineVariant: Color(0xFFDDE6F1),
      ),
      scaffoldBackgroundColor: SerawaiColors.cream,
    );

    final textTheme = GoogleFonts.nunitoTextTheme(base.textTheme).copyWith(
      displayLarge: GoogleFonts.breeSerif(
        color: SerawaiColors.navy,
      ),
      displayMedium: GoogleFonts.breeSerif(
        color: SerawaiColors.navy,
      ),
      displaySmall: GoogleFonts.breeSerif(
        color: SerawaiColors.navy,
      ),
      headlineLarge: GoogleFonts.breeSerif(
        color: SerawaiColors.navy,
      ),
      headlineMedium: GoogleFonts.breeSerif(
        color: SerawaiColors.navy,
      ),
      headlineSmall: GoogleFonts.breeSerif(
        color: SerawaiColors.navy,
      ),
      titleLarge: GoogleFonts.nunito(
        color: SerawaiColors.navy,
        fontWeight: FontWeight.w900,
      ),
      titleMedium: GoogleFonts.nunito(
        color: SerawaiColors.navy,
        fontWeight: FontWeight.w800,
      ),
      titleSmall: GoogleFonts.nunito(
        color: SerawaiColors.navy,
        fontWeight: FontWeight.w800,
      ),
      bodyLarge: GoogleFonts.nunito(
        color: SerawaiColors.navy,
        fontWeight: FontWeight.w600,
      ),
      bodyMedium: GoogleFonts.nunito(
        color: SerawaiColors.navy,
        fontWeight: FontWeight.w600,
      ),
      bodySmall: GoogleFonts.nunito(
        color: SerawaiColors.textMuted,
        fontWeight: FontWeight.w600,
      ),
      labelLarge: GoogleFonts.nunito(
        color: SerawaiColors.navy,
        fontWeight: FontWeight.w900,
      ),
      labelMedium: GoogleFonts.nunito(
        color: SerawaiColors.navy,
        fontWeight: FontWeight.w800,
      ),
      labelSmall: GoogleFonts.nunito(
        color: SerawaiColors.navy,
        fontWeight: FontWeight.w800,
      ),
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        foregroundColor: SerawaiColors.navy,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: GoogleFonts.breeSerif(
          color: SerawaiColors.navy,
          fontSize: 24,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFDCE6F1),
        thickness: 1,
        space: 1,
      ),

      // Keep global button constraints finite.
      // Size.fromHeight(...) sets width to double.infinity and can break
      // buttons that are placed directly inside a Row.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: SerawaiColors.blue,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 54),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: SerawaiColors.navy,
          side: const BorderSide(
            color: SerawaiColors.gold,
            width: 1.5,
          ),
          minimumSize: const Size(64, 52),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 13,
          ),
          textStyle: GoogleFonts.nunito(
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: SerawaiColors.blue,
      ),
    );
  }
}
