import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../datos/modelos.dart';

// ------------------------------------------------------------
// FOTO DE PROPIEDAD (ilustración dibujada con CustomPaint)
// Mismo estilo que la ciudad de la pantalla de bienvenida.
// Cuando conectemos la base de datos se puede cambiar por
// Image.network(url) usando la tabla fotos_propiedad.
// ------------------------------------------------------------
class FotoPropiedad extends StatelessWidget {
  final Espacio espacio;
  final int paleta;
  final BorderRadius radio;

  const FotoPropiedad({
    super.key,
    required this.espacio,
    this.paleta = 0,
    this.radio = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: radio,
      child: CustomPaint(
        painter: _EspacioPainter(espacio, paleta),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _Paleta {
  final Color pared;
  final Color piso;
  final Color mueble;
  final Color acento;
  const _Paleta(this.pared, this.piso, this.mueble, this.acento);
}

const List<_Paleta> _paletas = [
  _Paleta(Color(0xFFEFE9E1), Color(0xFFC49A6C), Color(0xFF7D7A8C), Color(0xFF5B3FC4)),
  _Paleta(Color(0xFFE6EDF1), Color(0xFFB98B5E), Color(0xFF5E6B7A), Color(0xFF2E9E5B)),
  _Paleta(Color(0xFFF4ECEF), Color(0xFFD2B48C), Color(0xFFB07D8C), Color(0xFF5B3FC4)),
  _Paleta(Color(0xFFEDE8FB), Color(0xFFA97E56), Color(0xFF6B5BA8), Color(0xFFE0A030)),
];

const Color _madera = Color(0xFF8B5E3C);
const Color _vidrio = Color(0xFFBFE3F5);
const Color _hoja = Color(0xFF7FD1A0);
const Color _hojaOscura = Color(0xFF5DBB86);
const Color _tronco = Color(0xFF6BB98A);
const Color _maceta = Color(0xFFE07A5F);
const Color _metal = Color(0xFFA8ACB6);
const Color _oscuro = Color(0xFF34313F);
const Color _blanco = Color(0xFFFFFFFF);

class _EspacioPainter extends CustomPainter {
  final Espacio espacio;
  final int paleta;

  _EspacioPainter(this.espacio, this.paleta);

  late Canvas _c;

  // Todo se dibuja en un lienzo base de 400 x 260 y se escala.
  static const double _anchoBase = 400;
  static const double _altoBase = 260;

  void _r(double x, double y, double w, double h, Color color, [double radio = 0]) {
    _c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(radio)),
      Paint()..color = color,
    );
  }

  void _o(double x, double y, double radio, Color color) {
    _c.drawCircle(Offset(x, y), radio, Paint()..color = color);
  }

  Color _claro(Color c, double t) => Color.lerp(c, _blanco, t)!;
  Color _oscurecer(Color c, double t) => Color.lerp(c, const Color(0xFF000000), t)!;

  @override
  void paint(Canvas canvas, Size size) {
    _c = canvas;
    final double escala = math.max(size.width / _anchoBase, size.height / _altoBase);
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(
      (size.width - _anchoBase * escala) / 2,
      (size.height - _altoBase * escala) / 2,
    );
    canvas.scale(escala);

    final _Paleta p = _paletas[paleta % _paletas.length];
    switch (espacio) {
      case Espacio.fachada:
        _fachada(p);
      case Espacio.sala:
        _sala(p);
      case Espacio.recamara:
        _recamara(p);
      case Espacio.cocina:
        _cocina(p);
      case Espacio.bano:
        _bano(p);
      case Espacio.estudio:
        _estudio(p);
    }
    canvas.restore();
  }

  // ---------------- elementos comunes ----------------
  void _interior(_Paleta p) {
    _r(0, 0, _anchoBase, _altoBase, p.pared);
    _r(0, 192, _anchoBase, 68, p.piso);
    for (double x = 0; x < _anchoBase; x += 50) {
      _r(x, 192, 1.5, 68, _oscurecer(p.piso, 0.12));
    }
    _r(0, 188, _anchoBase, 5, _oscurecer(p.pared, 0.08));
  }

  void _ventana(double x, double y, double w, double h) {
    _r(x - 5, y - 5, w + 10, h + 10, _blanco, 4);
    _r(x, y, w, h, _vidrio, 2);
    _o(x + w * 0.72, y + h * 0.32, h * 0.12, _claro(_vidrio, 0.6));
    _r(x + w / 2 - 2, y, 4, h, _blanco);
    _r(x, y + h / 2 - 2, w, 4, _blanco);
    _r(x - 10, y + h + 4, w + 20, 6, _blanco, 2);
  }

  void _planta(double x, double base) {
    _r(x - 14, base - 28, 28, 28, _maceta, 4);
    _o(x, base - 50, 18, _hoja);
    _o(x - 13, base - 38, 12, _hojaOscura);
    _o(x + 13, base - 40, 13, _hojaOscura);
  }

  void _cuadro(double x, double y, double w, double h, Color color) {
    _r(x, y, w, h, _oscuro, 3);
    _r(x + 5, y + 5, w - 10, h - 10, _claro(color, 0.8));
    final Path montana = Path()
      ..moveTo(x + 5, y + h - 5)
      ..lineTo(x + w * 0.38, y + h * 0.42)
      ..lineTo(x + w * 0.6, y + h * 0.65)
      ..lineTo(x + w * 0.75, y + h * 0.5)
      ..lineTo(x + w - 5, y + h - 5)
      ..close();
    _c.drawPath(montana, Paint()..color = _claro(color, 0.35));
    _o(x + w * 0.75, y + h * 0.3, h * 0.1, const Color(0xFFF2C94C));
  }

  // ---------------- espacios ----------------
  void _sala(_Paleta p) {
    _interior(p);
    _ventana(40, 45, 90, 90);
    _cuadro(225, 38, 92, 62, p.acento);
    _c.drawOval(
      const Rect.fromLTWH(140, 204, 250, 42),
      Paint()..color = _claro(p.acento, 0.78),
    );
    // sillón
    _r(165, 118, 200, 52, p.mueble, 14);
    _r(152, 140, 26, 58, _oscurecer(p.mueble, 0.1), 10);
    _r(352, 140, 26, 58, _oscurecer(p.mueble, 0.1), 10);
    _r(170, 160, 182, 32, _claro(p.mueble, 0.12), 8);
    _r(182, 128, 44, 34, _claro(p.acento, 0.35), 8);
    _r(300, 128, 44, 34, _claro(p.acento, 0.55), 8);
    _r(176, 196, 5, 9, _madera);
    _r(350, 196, 5, 9, _madera);
    // mesa de centro
    _r(205, 212, 130, 8, _madera, 3);
    _r(215, 220, 5, 16, _madera);
    _r(320, 220, 5, 16, _madera);
    _r(240, 202, 11, 10, _blanco, 2);
    _planta(100, 236);
  }

  void _recamara(_Paleta p) {
    _interior(p);
    _ventana(295, 40, 75, 85);
    _cuadro(120, 38, 82, 52, p.acento);
    _r(60, 100, 210, 70, p.mueble, 12);
    _r(50, 150, 230, 30, _blanco, 8);
    _r(75, 132, 75, 24, const Color(0xFFF7F6FB), 10);
    _r(180, 132, 75, 24, const Color(0xFFF7F6FB), 10);
    _r(50, 162, 230, 38, _claro(p.acento, 0.45), 8);
    _r(50, 162, 230, 8, _claro(p.acento, 0.25), 4);
    _r(58, 200, 6, 10, _madera);
    _r(266, 200, 6, 10, _madera);
    // buró y lámpara
    _r(290, 160, 55, 45, _madera, 4);
    _r(296, 181, 43, 2, _oscurecer(_madera, 0.2));
    _r(313, 140, 9, 20, _oscurecer(p.mueble, 0.2));
    final Path pantalla = Path()
      ..moveTo(303, 120)
      ..lineTo(332, 120)
      ..lineTo(338, 142)
      ..lineTo(297, 142)
      ..close();
    _c.drawPath(pantalla, Paint()..color = const Color(0xFFFFE6A8));
    _planta(372, 236);
  }

  void _cocina(_Paleta p) {
    _interior(p);
    // gabinetes superiores
    _r(20, 30, 270, 62, _claro(p.mueble, 0.4), 4);
    for (int i = 1; i < 4; i++) {
      _r(20 + i * 67.5, 30, 1.5, 62, _oscurecer(p.mueble, 0.05));
    }
    for (int i = 0; i < 4; i++) {
      _r(20 + i * 67.5 + 56, 66, 3, 16, _oscurecer(p.mueble, 0.2), 1);
    }
    // azulejo
    _r(20, 92, 270, 58, _claro(p.acento, 0.85));
    for (double x = 20; x < 290; x += 22.5) {
      _r(x, 92, 1, 58, _blanco);
    }
    _r(20, 111, 270, 1, _blanco);
    _r(20, 130, 270, 1, _blanco);
    // barra y gabinetes inferiores
    _r(14, 150, 282, 10, const Color(0xFFDAD6E0), 3);
    _r(20, 160, 270, 42, p.mueble, 3);
    _r(130, 160, 70, 42, const Color(0xFF3A3846), 3);
    _r(140, 170, 50, 22, const Color(0xFF5A5866), 3);
    _c.drawOval(const Rect.fromLTWH(140, 149, 20, 5), Paint()..color = _oscuro);
    _c.drawOval(const Rect.fromLTWH(170, 149, 20, 5), Paint()..color = _oscuro);
    // frutas
    _o(60, 143, 8, const Color(0xFFF2994A));
    _o(73, 144, 7, const Color(0xFFEB5757));
    _o(66, 138, 7, const Color(0xFF6FCF97));
    // refrigerador
    _r(305, 28, 75, 176, const Color(0xFFE4E6EC), 8);
    _r(305, 90, 75, 2, const Color(0xFFC9CCD4));
    _r(313, 50, 4, 30, _metal, 2);
    _r(313, 100, 4, 40, _metal, 2);
  }

  void _bano(_Paleta p) {
    _r(0, 0, _anchoBase, _altoBase, const Color(0xFFE6F0F3));
    for (double x = 0; x < _anchoBase; x += 25) {
      _r(x, 0, 1, 192, _blanco);
    }
    for (double y = 0; y < 192; y += 25) {
      _r(0, y, _anchoBase, 1, _blanco);
    }
    _r(0, 192, _anchoBase, 68, const Color(0xFFCFD8DC));
    for (double x = 0; x < _anchoBase; x += 40) {
      _r(x, 192, 1, 68, const Color(0xFFB9C4C9));
    }
    // espejo y lavabo
    _r(55, 35, 100, 75, _blanco, 14);
    _r(61, 41, 88, 63, _vidrio, 10);
    _r(40, 120, 130, 12, _blanco, 4);
    _r(100, 106, 5, 14, _metal, 2);
    _r(100, 106, 16, 4, _metal, 2);
    _r(50, 132, 110, 60, p.mueble, 4);
    _r(98, 152, 14, 3, _claro(p.mueble, 0.5), 1);
    // toalla
    _r(185, 70, 40, 3, _metal, 1);
    _r(190, 72, 30, 55, _claro(p.acento, 0.4), 4);
    // regadera y tina
    _r(232, 22, 158, 4, _metal, 2);
    _r(236, 26, 50, 110, _claro(p.acento, 0.65), 4);
    _r(235, 135, 150, 60, _blanco, 18);
    _r(230, 130, 160, 12, _blanco, 6);
    _r(360, 112, 5, 18, _metal, 2);
    _r(250, 205, 110, 14, _claro(p.acento, 0.5), 6);
  }

  void _estudio(_Paleta p) {
    _interior(p);
    _ventana(40, 40, 95, 82);
    // repisas con libros
    _r(240, 55, 130, 6, _madera, 2);
    final List<List<double>> libros1 = [
      [246, 30], [259, 34], [272, 26], [285, 32], [298, 28],
    ];
    final List<Color> colores = [
      p.acento,
      _maceta,
      const Color(0xFF2E9E5B),
      p.mueble,
      const Color(0xFFF2C94C),
    ];
    for (int i = 0; i < libros1.length; i++) {
      _r(libros1[i][0], 55 - libros1[i][1], 11, libros1[i][1], colores[i], 2);
    }
    _r(240, 105, 130, 6, _madera, 2);
    for (int i = 0; i < 3; i++) {
      _r(250 + i * 13.0, 105 - 26 - i * 2.0, 11, 26 + i * 2.0, colores[(i + 2) % colores.length], 2);
    }
    _r(343, 95, 14, 10, _maceta, 2);
    _o(350, 88, 10, _hoja);
    // escritorio
    _r(150, 148, 210, 9, _madera, 3);
    _r(158, 157, 7, 46, _oscurecer(_madera, 0.15));
    _r(345, 157, 7, 46, _oscurecer(_madera, 0.15));
    _r(288, 157, 55, 30, _oscurecer(_madera, 0.05), 3);
    _r(310, 170, 12, 3, _claro(_madera, 0.5), 1);
    // laptop
    _r(200, 104, 78, 44, _oscuro, 4);
    _r(205, 109, 68, 34, _claro(p.acento, 0.35), 2);
    _r(192, 146, 94, 4, const Color(0xFFB8B5C3), 2);
    _r(172, 136, 12, 12, _blanco, 3);
    // lámpara
    _r(320, 140, 22, 8, p.mueble, 3);
    _r(329, 112, 4, 30, p.mueble);
    _o(331, 110, 10, const Color(0xFFF2C94C));
    // silla
    _r(98, 128, 46, 50, p.mueble, 10);
    _r(92, 174, 60, 10, _oscurecer(p.mueble, 0.1), 4);
    _r(119, 184, 6, 16, _oscuro);
    _r(97, 200, 50, 4, _oscuro, 2);
  }

  void _fachada(_Paleta p) {
    const Rect cielo = Rect.fromLTWH(0, 0, _anchoBase, _altoBase);
    _c.drawRect(
      cielo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFCFE3F7), Color(0xFFF3F0FB)],
        ).createShader(cielo),
    );
    _o(340, 45, 22, const Color(0xFFFFE08A));
    _o(70, 50, 14, _blanco);
    _o(88, 44, 18, _blanco);
    _o(106, 52, 13, _blanco);
    _r(0, 214, _anchoBase, 46, const Color(0xFF9ED9B3));
    _r(0, 206, _anchoBase, 10, const Color(0xFFDCD8E4));

    final Color edificio = _claro(p.acento, 0.62);
    _r(110, 58, 180, 150, edificio, 6);
    _r(100, 46, 200, 16, _claro(p.acento, 0.2), 4);
    for (int fila = 0; fila < 3; fila++) {
      for (int col = 0; col < 3; col++) {
        if (fila == 2 && col == 1) continue; // lugar de la puerta
        _r(130 + col * 55.0, 76 + fila * 38.0, 30, 24, const Color(0xFFEDE8FB), 3);
      }
    }
    _r(182, 166, 36, 42, _madera, 4);
    _o(210, 188, 2.5, const Color(0xFFF2C94C));
    // árboles (como en la ilustración de bienvenida)
    _r(58, 186, 4, 26, _tronco);
    _o(60, 178, 28, _hoja);
    _r(343, 184, 4, 26, _tronco);
    _o(345, 176, 30, _hoja);
    _o(118, 206, 10, _hojaOscura);
    _o(282, 206, 10, _hojaOscura);
  }

  @override
  bool shouldRepaint(covariant _EspacioPainter oldDelegate) =>
      oldDelegate.espacio != espacio || oldDelegate.paleta != paleta;
}
