import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminColors {
  static const Color emerald = Color(0xFF0B7A3E);
  static const Color freshGreen = Color(0xFF189C46);
  static const Color limeAccent = Color(0xFF70C81D);
  static const Color deepForest = Color(0xFF074F28);
  static const Color softMint = Color(0xFFE9F6EE);

  static const Color canvas = Color(0xFFF3F7F4);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFDCE8DF);
  static const Color textPrimary = Color(0xFF102A1C);
  static const Color textSecondary = Color(0xFF567060);
  static const Color amber = Color(0xFFD98A00);
  static const Color amberSoft = Color(0xFFFFF4D6);
  static const Color danger = Color(0xFFD93025);
  static const Color dangerSoft = Color(0xFFFDECEB);
  static const Color info = Color(0xFF1A73E8);
  static const Color infoSoft = Color(0xFFE8F0FE);
}

class AdminTheme {
  static ThemeData get theme {
    final textTheme = GoogleFonts.cairoTextTheme();
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AdminColors.emerald,
        primary: AdminColors.emerald,
        secondary: AdminColors.freshGreen,
        surface: AdminColors.card,
      ),
      scaffoldBackgroundColor: AdminColors.canvas,
      textTheme: textTheme.apply(
        bodyColor: AdminColors.textPrimary,
        displayColor: AdminColors.textPrimary,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AdminColors.emerald,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          textStyle: GoogleFonts.cairo(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AdminColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AdminColors.emerald, width: 1.5),
        ),
      ),
    );
  }
}

String formatYerAdmin(num amount) {
  final str = amount.round().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    final pos = str.length - i;
    buffer.write(str[i]);
    if (pos > 1 && pos % 3 == 1) buffer.write(',');
  }
  return '${buffer.toString()} ر.ي';
}
