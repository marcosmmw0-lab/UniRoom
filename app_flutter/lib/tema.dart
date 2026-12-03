import 'package:flutter/material.dart';

// ------------------------------------------------------------
// COLORES DE LA APLICACIÓN (los mismos de la Tarea 7)
// ------------------------------------------------------------
const Color colorPrimario = Color(0xFF5B3FC4);
const Color colorClaro = Color(0xFFEDE8FB);
const Color colorTextoSecundario = Color(0xFF6B6880);

// Colores de apoyo (tomados del diseño conceptual)
const Color colorTexto = Color(0xFF1F1B2E);
const Color colorFondo = Color(0xFFF7F5FC);
const Color colorBorde = Color(0xFFE6E3EF);
const Color colorPrecio = Color(0xFF2E9E5B); // precios en verde
const Color colorEstrella = Color(0xFFF5B301);
const Color colorBurbuja = Color(0xFFF1F0F6); // mensajes recibidos
const Color colorError = Color(0xFFE5484D);
const Color colorDegradado = Color(0xFFE6DFFB); // fondo de bienvenida

// ------------------------------------------------------------
// TEMA GENERAL
// ------------------------------------------------------------
ThemeData temaUniRoom() {
  final OutlineInputBorder bordeSinLinea = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide.none,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: colorPrimario,
      primary: colorPrimario,
    ),
    scaffoldBackgroundColor: Colors.white,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: colorTexto,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: colorTexto,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorFondo,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: bordeSinLinea,
      enabledBorder: bordeSinLinea,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: colorPrimario, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: colorError, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: colorError, width: 1.6),
      ),
      hintStyle: const TextStyle(color: colorTextoSecundario),
      prefixIconColor: colorTextoSecundario,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: colorPrimario,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorPrimario,
        minimumSize: const Size(0, 52),
        side: const BorderSide(color: colorClaro, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: colorPrimario),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: colorBorde, space: 1),
  );
}
