import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'pantallas/bienvenida.dart';
import 'tema.dart';

// ------------------------------------------------------------
// PUNTO DE ENTRADA
// ------------------------------------------------------------
void main() {
  runApp(const MyApp());
}

// ------------------------------------------------------------
// APLICACIÓN PRINCIPAL
// Los colores (colorPrimario, colorClaro, colorTextoSecundario)
// ahora viven en lib/tema.dart para usarlos en todas las pantallas.
// ------------------------------------------------------------
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniRoom',
      debugShowCheckedModeBanner: false,
      theme: temaUniRoom(),
      // Calendarios, relojes y diálogos en español
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX'), Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // Primera pantalla
      home: const PantallaBienvenida(),
    );
  }
}
