import 'package:flutter/material.dart';

class AppColors {
  // ✅ Background πιο “soft” (όχι άσπρο)
  // ✅ Background ΠΟΛΥ ανοιχτό (mint-white) για να “κάθονται” οι κάρτες ωραία
  static const bg = Color(0xFFF1F7F4);

  // ✅ Το πράσινο που ζήτησες (accent)
  static const accentGreen = Color(0xFF57C785);

  // ✅ Το πιο “sharp” green που είχες, το κρατάμε για gradients/δευτερεύοντα
  static const secondaryGreen = Color(0xFF7ADB25);

  // ✅ Primary = Blue/Teal (μπλε-πράσινο)
  static const primaryBlue = Color(0xFF0B6FAF);

  static const deepTeal = Color(0xFF0B4B5A); // κρατάμε αυτό για “σκούρο”

  // ✅ Soft tint για selected backgrounds
  static const tint = Color(0xFFE6F2F1);

  // ─── Status badges & markers ──────────────────────────────────────────────
  static const statusHiringFg = Color(0xFF1B5E20); // σκούρο πράσινο
  static const statusHiringBg = Color(0xFFE8F5E9); // ανοιχτό πράσινο
  static const statusOpenToWorkFg = Color(0xFF0D47A1); // σκούρο μπλε
  static const statusOpenToWorkBg = Color(0xFFE3F2FD); // ανοιχτό μπλε
  static const statusOpenToOppFg = Color(0xFF4A148C); // σκούρο μωβ
  static const statusOpenToOppBg = Color(0xFFF3E5F5); // ανοιχτό μωβ
  static const statusNewInCityFg = Color(0xFF004D40); // σκούρο teal
  static const statusNewInCityBg = Color(0xFFE0F2F1); // ανοιχτό teal
  static const statusPrivateFg = Color(0xFF757575); // γκρι
  static const statusPrivateBg = Color(0xFFF5F5F5); // ανοιχτό γκρι

  // ─── Rating badges ────────────────────────────────────────────────────────
  static const ratingElite = Color(0xFF9C27B0); // 🟣 μωβ
  static const ratingActive = Color(0xFF388E3C); // 🟢 πράσινο
  static const ratingRegular = Color(0xFF1976D2); // 🔵 μπλε
  static const ratingRookie = Color(0xFFF57C00); // 🟠 πορτοκαλί
  static const ratingInactive = Color(0xFFD32F2F); // 🔴 κόκκινο

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBlue, secondaryGreen],
  );
}

class AppTheme {
  static ThemeData light() {
    final scheme = const ColorScheme(
      brightness: Brightness.light,

      primary: AppColors.primaryBlue,
      onPrimary: Colors.white,

      secondary: AppColors.secondaryGreen,
      onSecondary: Colors.white,

      // δεν χρησιμοποιούμε κίτρινα/tertiary accents
      tertiary: AppColors.deepTeal,
      onTertiary: Colors.white,

      surface: Colors.white,
      onSurface: Color(0xFF0B1B1A),

      error: Color(0xFFB3261E),
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,

      // ✅ Cards clean
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: Color(0xFF0B1B1A),
        elevation: 0,
        centerTitle: true,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor:
            Colors.transparent, // ✅ αφήνουμε το wrapper να βάψει/blur
        indicatorColor: AppColors.accentGreen.withOpacity(0.22),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: selected ? Colors.white : Colors.white70,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: selected ? AppColors.accentGreen : Colors.white70,
          );
        }),
      ),

      // ✅ Inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.deepTeal.withOpacity(0.18)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.deepTeal.withOpacity(0.14)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: AppColors.primaryBlue,
            width: 1.6,
          ),
        ),
      ),

      // ✅ Buttons
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accentGreen,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryBlue,
          side: BorderSide(color: AppColors.primaryBlue.withOpacity(0.28)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),

      // ✅ Chips / small badges
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.tint,
        selectedColor: AppColors.deepTeal.withOpacity(0.18),
        labelStyle: const TextStyle(color: Color(0xFF0B1B1A)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        side: BorderSide(color: AppColors.deepTeal.withOpacity(0.12)),
      ),
    );
  }
}
