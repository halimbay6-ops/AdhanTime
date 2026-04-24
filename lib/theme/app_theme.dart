import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/app_settings.dart';

class AppTheme {
  static ThemeData fromSettings(AppSettings s) {
    final accent = Color(s.accentColorArgb);
    const dark = true;
    final base = ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: accent,
        surface: const Color(0xFF0B1220),
      ),
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        foregroundColor: Colors.white,
        titleTextStyle: GoogleFonts.cairo(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w600),
      ),
    );

    final textTheme = s.font == AppFont.cairo
        ? GoogleFonts.cairoTextTheme(base.textTheme)
        : GoogleFonts.amiriTextTheme(base.textTheme);

    return base.copyWith(
      textTheme: textTheme.apply(
        bodyColor: dark ? Colors.white : const Color(0xFF1A1A1A),
        displayColor: dark ? Colors.white : const Color(0xFF1A1A1A),
      ),
    );
  }
}
