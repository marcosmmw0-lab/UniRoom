import 'dart:math' as math;

import 'package:flutter/material.dart';

// ------------------------------------------------------------
// FUNCIONES DE APOYO (formato, distancia, navegación)
// ------------------------------------------------------------

/// 4900 -> "$4,900"
String formatoPrecio(num valor) {
  final int entero = valor.round();
  final String digitos = entero.abs().toString();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < digitos.length; i++) {
    if (i > 0 && (digitos.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digitos[i]);
  }
  final String signo = entero < 0 ? '-' : '';
  return '$signo\$${buffer.toString()}';
}

/// 10:30 AM
String formatoHora(DateTime fecha) {
  final int hora = fecha.hour % 12 == 0 ? 12 : fecha.hour % 12;
  final String minutos = fecha.minute.toString().padLeft(2, '0');
  final String periodo = fecha.hour < 12 ? 'AM' : 'PM';
  return '$hora:$minutos $periodo';
}

const List<String> _meses = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

/// 27 nov 2026
String formatoFecha(DateTime fecha) =>
    '${fecha.day} ${_meses[fecha.month - 1]} ${fecha.year}';

/// 0.8 -> "800 m" | 2.35 -> "2.4 km"
String formatoDistancia(double km) {
  if (km < 1) return '${(km * 1000).round()} m';
  return '${km.toStringAsFixed(1)} km';
}

/// Distancia en línea recta entre dos coordenadas (fórmula de Haversine).
/// Es la misma que calcula la vista v_propiedades_distancia en MySQL.
double distanciaKm(double lat1, double lng1, double lat2, double lng2) {
  const double radioTierra = 6371.0;
  double rad(double grados) => grados * math.pi / 180;
  final double dLat = rad(lat2 - lat1);
  final double dLng = rad(lng2 - lng1);
  final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return radioTierra * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// Caminando a 4.8 km/h
int minutosCaminando(double km) => (km / 4.8 * 60).round();

/// Minúsculas y sin acentos, para búsquedas.
String normalizar(String texto) {
  const String con = 'áéíóúüÁÉÍÓÚÜ';
  const String sin = 'aeiouuaeiouu';
  final StringBuffer buffer = StringBuffer();
  for (final String letra in texto.split('')) {
    final int indice = con.indexOf(letra);
    buffer.write(indice >= 0 ? sin[indice] : letra);
  }
  return buffer.toString().toLowerCase().trim();
}

/// Mensaje temporal en la parte de abajo.
void mostrarMensaje(BuildContext context, String texto) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(texto),
      duration: const Duration(milliseconds: 1800),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

/// Abre una pantalla nueva.
Future<T?> irA<T>(BuildContext context, Widget pantalla) {
  return Navigator.of(context).push<T>(
    MaterialPageRoute<T>(builder: (_) => pantalla),
  );
}
