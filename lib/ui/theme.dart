import 'package:flutter/material.dart';

class BlameColors {
  static const bg = Color(0xFF0F0E0C);
  static const surface = Color(0xFF1A1812);
  static const surface2 = Color(0xFF2A2820);
  static const border = Color(0xFF3A3520);
  static const border2 = Color(0xFF4A4535);
  static const red = Color(0xFFE63946);
  static const redDark = Color(0xFF8B1A20);
  static const redDeep = Color(0xFF2A1215);
  static const cream = Color(0xFFFFF3D0);
  static const gold = Color(0xFFFAC775);
  static const muted = Color(0xFF6B6450);
  static const mutedDark = Color(0xFF4A4535);
  static const mutedDeeper = Color(0xFF3A3520);
  static const purple = Color(0xFF7F77DD);
  static const blue = Color(0xFF378ADD);
  static const green = Color(0xFF1D9E75);
  static const instagram = Color(0xFFC13584);
  static const twitter = Color(0xFF1DA1F2);
  static const whatsapp = Color(0xFF25D366);
}

class BlameTheme {
  static ThemeData get theme {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = base.textTheme.apply(
      fontFamily: 'Courier New',
      bodyColor: BlameColors.cream,
      displayColor: BlameColors.cream,
    );

    return base.copyWith(
      scaffoldBackgroundColor: BlameColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: BlameColors.red,
        surface: BlameColors.surface,
        onSurface: BlameColors.cream,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: BlameColors.bg,
        foregroundColor: BlameColors.cream,
        elevation: 0,
      ),
      textTheme: textTheme.copyWith(
        bodySmall: textTheme.bodySmall?.copyWith(color: BlameColors.muted),
      ),
      primaryTextTheme: textTheme,
      iconTheme: const IconThemeData(color: BlameColors.cream),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: BlameColors.bg,
        border: OutlineInputBorder(
          borderSide: const BorderSide(color: BlameColors.border2),
          borderRadius: BorderRadius.circular(3),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: BlameColors.border2),
          borderRadius: BorderRadius.circular(3),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: BlameColors.gold, width: 1.5),
          borderRadius: BorderRadius.circular(3),
        ),
        hintStyle: const TextStyle(
          color: BlameColors.mutedDeeper,
          fontFamily: 'Courier New',
        ),
        labelStyle: const TextStyle(
          color: BlameColors.muted,
          fontFamily: 'Courier New',
        ),
      ),
    );
  }
}
