import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary = Color(0xFF4C35A0);
  static const Color violet = Color(0xFF8B5CF6);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color emerald = Color(0xFF10B981);
  static const Color amber = Color(0xFFF59E0B);
  static const Color rose = Color(0xFFF43F5E);
  
  static const Color bgLight = Color(0xFFF8F7FF);
  static const Color bgDark = Color(0xFF0F0B1E);
  static const Color cardLight = Colors.white;
  static const Color cardDark = Color(0xFF1C1535);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [primary, violet, cyan],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF2D1B69), primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static final List<BoxShadow> softShadows = [
    BoxShadow(
      color: primary.withOpacity(0.15),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primary,
        secondary: violet,
        tertiary: cyan,
        surface: cardLight,
        background: bgLight,
        error: rose,
      ),
      scaffoldBackgroundColor: bgLight,
      cardTheme: CardTheme(
        color: cardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      textTheme: _buildTextTheme(Brightness.light),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: violet,
        secondary: cyan,
        tertiary: emerald,
        surface: cardDark,
        background: bgDark,
        error: rose,
      ),
      scaffoldBackgroundColor: bgDark,
      cardTheme: CardTheme(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
      textTheme: _buildTextTheme(Brightness.dark),
    );
  }

  static TextTheme _buildTextTheme(Brightness brightness) {
    final baseTextTheme = brightness == Brightness.light 
        ? Typography.material2021().black 
        : Typography.material2021().white;
    
    return baseTextTheme.copyWith(
      displayLarge: GoogleFonts.syne(textStyle: baseTextTheme.displayLarge, fontWeight: FontWeight.bold),
      displayMedium: GoogleFonts.syne(textStyle: baseTextTheme.displayMedium, fontWeight: FontWeight.bold),
      displaySmall: GoogleFonts.syne(textStyle: baseTextTheme.displaySmall, fontWeight: FontWeight.bold),
      headlineLarge: GoogleFonts.syne(textStyle: baseTextTheme.headlineLarge, fontWeight: FontWeight.bold),
      headlineMedium: GoogleFonts.syne(textStyle: baseTextTheme.headlineMedium, fontWeight: FontWeight.bold),
      headlineSmall: GoogleFonts.syne(textStyle: baseTextTheme.headlineSmall, fontWeight: FontWeight.bold),
      titleLarge: GoogleFonts.syne(textStyle: baseTextTheme.titleLarge, fontWeight: FontWeight.w600),
      titleMedium: GoogleFonts.syne(textStyle: baseTextTheme.titleMedium, fontWeight: FontWeight.w600),
      titleSmall: GoogleFonts.syne(textStyle: baseTextTheme.titleSmall, fontWeight: FontWeight.w600),
      
      bodyLarge: GoogleFonts.dmSans(textStyle: baseTextTheme.bodyLarge),
      bodyMedium: GoogleFonts.dmSans(textStyle: baseTextTheme.bodyMedium),
      bodySmall: GoogleFonts.dmSans(textStyle: baseTextTheme.bodySmall),
      
      labelLarge: GoogleFonts.dmSans(textStyle: baseTextTheme.labelLarge, fontWeight: FontWeight.w500),
      labelMedium: GoogleFonts.dmSans(textStyle: baseTextTheme.labelMedium, fontWeight: FontWeight.w500),
      labelSmall: GoogleFonts.dmSans(textStyle: baseTextTheme.labelSmall, fontWeight: FontWeight.w500),
    );
  }

  static TextStyle get numberStyle => GoogleFonts.jetBrainsMono();
}
