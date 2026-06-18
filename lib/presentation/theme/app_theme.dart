import 'package:flutter/material.dart';

class AppTheme {
  // ── Nutrición Yavirac – Paleta de Salud & Bienestar ──
  static const Color darkBg    = Color(0xFF0D1A12); // Verde oscuro profundo
  static const Color darkCard  = Color(0xFF152218); // Verde muy oscuro
  static const Color primaryIndigo  = Color(0xFF4CAF50); // Verde esmeralda (primario)
  static const Color secondaryTeal  = Color(0xFFFF8C42); // Naranja cálido (secundario)
  static const Color accentRose     = Color(0xFFEF5350); // Rojo alerta
  static const Color textMain  = Color(0xFFF1F8E9); // Blanco verdoso
  static const Color textMuted = Color(0xFF90A080); // Verde grisáceo

  // Modern Linear Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient tealGradient = LinearGradient(
    colors: [Color(0xFFFF8C42), Color(0xFFE64A19)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF0A1A0D), darkBg],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Theme Mode Settings
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: darkBg,
      primaryColor: primaryIndigo,
      cardColor: darkCard,
      colorScheme: const ColorScheme.dark(
        primary: primaryIndigo,
        secondary: secondaryTeal,
        error: accentRose,
        surface: darkCard,
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(color: textMain, fontWeight: FontWeight.bold, letterSpacing: -0.5),
        titleLarge: TextStyle(color: textMain, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textMain),
        bodyMedium: TextStyle(color: textMuted),
      ),
      cardTheme: CardTheme(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF2A4030), width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF1B2E20).withValues(alpha: 0.5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2A4030)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2A4030)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryIndigo, width: 2),
        ),
        labelStyle: const TextStyle(color: textMuted),
        hintStyle: const TextStyle(color: textMuted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryIndigo,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }

  // Premium Glassmorphism decoration helper
  static BoxDecoration glassDecoration({
    Color? color,
    double opacity = 0.4,
    double blur = 10,
    double radius = 16,
  }) {
    return BoxDecoration(
      color: (color ?? const Color(0xFF1B2E20)).withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.08),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.30),
          blurRadius: 15,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
