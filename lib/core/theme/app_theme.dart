import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Fondo base oscuro azulado del prototipo
  static const Color background = Color(0xFF141B29);
  static const Color surfaceCard = Color(0xFF192234);
  static const Color surfacePill = Color(0xFF1D2638);
  static const Color borderSubtle = Color(0xFF2D394F);

  // Paleta neón principal del prototipo
  static const Color neonPink = Color(0xFFF25781);
  static const Color neonMagenta = Color(0xFFF24495);
  static const Color neonCoral = Color(0xFFF26F63);
  static const Color neonOrange = Color(0xFFF29441);
  static const Color neonAmber = Color(0xFFF2A03D);

  // Tipografía
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB4BED0);
  static const Color textMuted = Color(0xFF8C97AC);

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      neonMagenta,
      neonPink,
      neonCoral,
      neonOrange,
      neonAmber,
    ],
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neonPink,
        secondary: AppColors.neonAmber,
        surface: AppColors.surfaceCard,
      ),
      fontFamily: 'Roboto',
    );
  }
}