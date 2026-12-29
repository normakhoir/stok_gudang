import 'package:flutter/material.dart';

/// Token desain dari Figma ("Final Project Sems 5", section "Staf").
/// Semua layar memakai token ini, jangan menulis ulang nilai warna/ukuran.
class AppColors {
  static const orange = Color(0xFFFF5900); // aksen utama (tombol, ikon logo, link)
  static const field = Color(0xFFE9E9E9); // latar kolom isian
  static const hint = Color(0x73000000); // teks hint (hitam 45%)
  static const black = Color(0xFF000000);
  static const white = Color(0xFFFFFFFF);
  static const ink = Color(0xFF1B1F27); // teks utama
  static const sub = Color(0xFF4A5260); // teks sekunder
  static const line = Color(0xFFE6E6E6); // garis pemisah
  static const danger = Color(0xFFD32F2F); // ikon hapus
}

class AppRadius {
  static const field = 15.0; // kolom isian & tombol
  static const logo = 25.0;
}

class AppTheme {
  static const fontFamily = 'Roboto';

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamily: fontFamily,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.orange,
          primary: AppColors.orange,
          surface: AppColors.white,
        ),
        scaffoldBackgroundColor: AppColors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.white,
          surfaceTintColor: Colors.transparent,
          foregroundColor: AppColors.black,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.field,
          hintStyle: const TextStyle(color: AppColors.hint, fontSize: 16),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 27, vertical: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.field),
            borderSide: BorderSide.none,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.orange,
            foregroundColor: AppColors.white,
            minimumSize: const Size.fromHeight(43),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.field)),
            textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
          ),
        ),
      );
}
