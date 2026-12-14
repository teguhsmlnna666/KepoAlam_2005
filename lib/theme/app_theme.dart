import 'package:flutter/material.dart';

/// Warna dan gaya tampilan aplikasi.
class AppTheme {
  static final ThemeData light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF2E7D32),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFC8E6C9),
      onPrimaryContainer: Color(0xFF1B5E20),
      secondary: Color(0xFFE8F5E9),
      onSecondary: Color(0xFF2E7D32),
      error: Color(0xFFC62828),
      onError: Colors.white,
      surface: Color(0xFFF8F5F0),
      onSurface: Color(0xFF3E2723),
      onSurfaceVariant: Color(0xFF6D4C41),
      surfaceContainerHighest: Color(0xFFF0E9E0),
      outline: Color(0xFFE0D6C9),
    ),
    cardColor: Colors.white,
  );

  static final ThemeData dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF4CAF50),
      onPrimary: Color(0xFF0A1F0C),
      primaryContainer: Color(0xFF2E4D31),
      onPrimaryContainer: Color(0xFF4CAF50),
      secondary: Color(0xFF3E4A3D),
      onSecondary: Color(0xFFF0EBE5),
      error: Color(0xFFEF5350),
      onError: Color(0xFF1C2A1F),
      surface: Color(0xFF1C2A1F),
      onSurface: Color(0xFFF0EBE5),
      onSurfaceVariant: Color(0xFFD7CFC4),
      surfaceContainerHighest: Color(0xFF252F26),
      outline: Color(0xFF3E4A3D),
    ),
    cardColor: Color(0xFF2D3A2E),
  );

  /// Menyusun tema dari warna yang dipilih.
  static ThemeData _build(ColorScheme scheme, {required Color cardColor}) {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: scheme.primaryContainer,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
    );
  }
}