import 'package:flutter/material.dart';

/// Estilo «pegatinas»: stickers troquelados sobre una mesa punteada.
const Color lima = Color(0xFFD7FF3A);
const Color tintaPegatina = Color(0xFF111111);
const Color violetaContador = Color(0xFF6A45E8);
const Color ambarContador = Color(0xFF9A5B00);

ThemeData temaPegatinas(Brightness brightness) {
  final oscuro = brightness == Brightness.dark;
  final fondo = oscuro ? const Color(0xFF121218) : const Color(0xFFF1F4F8);
  final superficie = oscuro ? const Color(0xFF1A2029) : Colors.white;
  final texto = oscuro ? const Color(0xFFE6EDF3) : const Color(0xFF17202A);
  final suave = oscuro ? const Color(0xFF9AA7B4) : const Color(0xFF56636F);
  final acento = oscuro ? lima : const Color(0xFF4A5D00);

  final scheme = ColorScheme.fromSeed(seedColor: lima, brightness: brightness).copyWith(
    primary: acento,
    onPrimary: oscuro ? tintaPegatina : Colors.white,
    secondaryContainer: oscuro ? const Color(0xFF2A3140) : const Color(0xFFDDE3EA),
    onSecondaryContainer: texto,
    surface: fondo,
    onSurface: texto,
    onSurfaceVariant: suave,
    surfaceContainerLowest: superficie,
    surfaceContainerLow: superficie,
    surfaceContainer: superficie,
    surfaceContainerHigh: superficie,
    surfaceContainerHighest: oscuro ? const Color(0xFF242B36) : const Color(0xFFE4E9EF),
  );

  const boton = TextStyle(fontFamily: 'Manrope', fontSize: 16, fontWeight: FontWeight.w800);
  final base = ThemeData(colorScheme: scheme, fontFamily: 'Manrope');
  return base.copyWith(
    scaffoldBackgroundColor: fondo,
    appBarTheme: AppBarTheme(
      backgroundColor: fondo,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontFamily: 'Manrope', fontSize: 26, fontWeight: FontWeight.w800, color: texto),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, 56)),
        textStyle: const WidgetStatePropertyAll(boton),
        backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled) ? scheme.surfaceContainerHighest : lima),
        foregroundColor:
            WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? suave : tintaPegatina),
      ),
    ),
  );
}
