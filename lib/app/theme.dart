import 'package:flutter/material.dart';

ThemeData buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  const primary = Color(0xFF16A36A);
  final background = Color(dark ? 0xFF0B1220 : 0xFFF7F9FC);
  final surface = Color(dark ? 0xFF151F30 : 0xFFFFFFFF);
  final text = Color(dark ? 0xFFF5F7FA : 0xFF172033);
  final secondary = Color(dark ? 0xFF9AA7B8 : 0xFF68758A);

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
    ).copyWith(
      primary: primary,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: text,
      onSurfaceVariant: secondary,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardTheme(
      color: surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
