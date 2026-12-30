import 'package:flutter/material.dart';

class AniColors {
  static const Color bg = Color(0xFF0A0A0D);
  static const Color surface = Color(0xFF141418);
  static const Color card = Color(0xFF1C1C23);
  static const Color cardHover = Color(0xFF262630);
  static const Color border = Color(0xFF2B2B36);
  static const Color red = Color(0xFFE50914);
  static const Color redDark = Color(0xFFB20710);
  static const Color gold = Color(0xFFFFC107);
  static const Color emerald = Color(0xFF22C55E);
  static const Color cyan = Color(0xFF38BDF8);
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFFA1A1AA);
  static const Color textMuted = Color(0xFF71717A);
}

class AniTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AniColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: AniColors.red,
        onPrimary: Colors.white,
        secondary: AniColors.gold,
        surface: AniColors.surface,
        onSurface: AniColors.textPrimary,
        error: Color(0xFFEF4444),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: AniColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: AniColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF0F0F13),
        selectedItemColor: AniColors.textPrimary,
        unselectedItemColor: AniColors.textMuted,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
      cardTheme: CardThemeData(
        color: AniColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AniColors.border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AniColors.card,
        hintStyle: const TextStyle(color: AniColors.textMuted, fontSize: 14),
        labelStyle: const TextStyle(
          color: AniColors.textSecondary,
          fontSize: 13,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AniColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AniColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AniColors.red, width: 1.5),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AniColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AniColors.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AniColors.cardHover,
        contentTextStyle: const TextStyle(
          color: AniColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: const DividerThemeData(
        color: AniColors.border,
        thickness: 1,
      ),
    );
  }
}
