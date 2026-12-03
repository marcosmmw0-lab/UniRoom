import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import 'inicio_sesion.dart';
import 'principal.dart';
import 'registro.dart';

// ------------------------------------------------------------
// PANTALLA 1: BIENVENIDA (diseño original de la Tarea 7)
// Ahora los botones sí navegan a Registro, Inicio de sesión
// o entran como invitado.
// ------------------------------------------------------------
class PantallaBienvenida extends StatelessWidget {
  const PantallaBienvenida({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colorDegradado, Colors.white],
            stops: [0.0, 0.7],
          ),
        ),
        child: SafeArea(
          child: Center(
            // Ancho máximo para que se vea como celular en pantallas grandes
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                children: [
                  const SizedBox(height: 32),

                  // Logo
                  const LogoUniRoom(),
                  const SizedBox(height: 20),

                  // Nombre de la app
                  const Text(
                    'UniRoom',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: colorPrimario,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Eslogan
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      'Encuentra tu lugar ideal para estudiar y vivir.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.45,
                        color: colorTextoSecundario,
                      ),
                    ),
                  ),

                  // Ilustración de la ciudad
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: AspectRatio(
                        aspectRatio: 390 / 200,
                        child: CustomPaint(
                          painter: CiudadPainter(),
                        ),
                      ),
                    ),
                  ),

                  // Botones de acceso
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                    child: Column(
                      children: [
                        BotonUniRoom(
                          texto: 'Crear cuenta',
                          tipo: TipoBoton.principal,
                          onPressed: () => irA(context, const PantallaRegistro()),
                        ),
                        const SizedBox(height: 12),
                        BotonUniRoom(
                          texto: 'Iniciar sesión',
                          tipo: TipoBoton.secundario,
                          onPressed: () => irA(context, const PantallaInicioSesion()),
                        ),
                        const SizedBox(height: 4),
                        BotonUniRoom(
                          texto: 'Saltar por ahora',
                          tipo: TipoBoton.texto,
                          onPressed: () {
                            estado.entrarComoInvitado();
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (_) => const PantallaPrincipal()),
                              (ruta) => false,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// ILUSTRACIÓN: CIUDAD CON EDIFICIOS Y ÁRBOLES (sin cambios)
// ------------------------------------------------------------
class CiudadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double escala = size.width / 390;

    Paint pincel(Color color) => Paint()..color = color;

    void rectangulo(
      double x,
      double y,
      double ancho,
      double alto,
      Color color, [
      double radio = 4,
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x * escala, y * escala, ancho * escala, alto * escala),
          Radius.circular(radio * escala),
        ),
        pincel(color),
      );
    }

    const Color edificioClaro = Color(0xFFC9BDF2);
    const Color edificioOscuro = Color(0xFFB3A3EC);
    const Color ventana = Color(0xFFEDE8FB);

    // Edificios
    rectangulo(40, 70, 70, 130, edificioClaro);
    rectangulo(120, 30, 80, 170, edificioOscuro);
    rectangulo(210, 85, 65, 115, edificioClaro);
    rectangulo(285, 55, 75, 145, edificioOscuro);

    // Ventanas (dos columnas por edificio)
    void ventanas(double x0, double y0, int filas, double separacionX) {
      for (int fila = 0; fila < filas; fila++) {
        rectangulo(x0, y0 + fila * 30, 14, 14, ventana, 2);
        rectangulo(x0 + separacionX, y0 + fila * 30, 14, 14, ventana, 2);
      }
    }

    ventanas(52, 85, 3, 32);
    ventanas(135, 48, 4, 35);
    ventanas(222, 100, 2, 28);
    ventanas(298, 72, 3, 34);

    // Árboles: [x, y, radio, y del tronco, alto del tronco]
    const List<List<double>> arboles = [
      [25, 165, 26, 175, 25],
      [115, 172, 22, 180, 20],
      [205, 170, 24, 180, 20],
      [365, 165, 26, 175, 25],
    ];

    for (final List<double> arbol in arboles) {
      canvas.drawCircle(
        Offset(arbol[0] * escala, arbol[1] * escala),
        arbol[2] * escala,
        pincel(const Color(0xFF7FD1A0)),
      );
      rectangulo(
        arbol[0] - 2,
        arbol[3],
        4,
        arbol[4],
        const Color(0xFF6BB98A),
        0,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
