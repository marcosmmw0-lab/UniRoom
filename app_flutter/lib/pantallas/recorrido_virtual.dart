import 'package:flutter/material.dart';

import '../datos/modelos.dart';
import '../tema.dart';
import '../widgets/foto_propiedad.dart';

// ------------------------------------------------------------
// PANTALLA: RECORRIDO VIRTUAL (propuesta 04)
// Desliza o usa las flechas para pasar de un espacio a otro.
// Al conectar la BD cada espacio puede mostrar su foto 360°
// (tabla recorridos_virtuales.url_imagen).
// ------------------------------------------------------------
class PantallaRecorridoVirtual extends StatefulWidget {
  final Propiedad propiedad;
  final int inicial;
  const PantallaRecorridoVirtual({super.key, required this.propiedad, this.inicial = 0});

  @override
  State<PantallaRecorridoVirtual> createState() => _PantallaRecorridoVirtualState();
}

class _PantallaRecorridoVirtualState extends State<PantallaRecorridoVirtual> {
  static const Color _fondo = Color(0xFF14111F);
  late final PageController _paginas = PageController(initialPage: widget.inicial);
  late int _actual = widget.inicial;

  List<Espacio> get _espacios => widget.propiedad.espacios;

  @override
  void dispose() {
    _paginas.dispose();
    super.dispose();
  }

  void _ir(int i) {
    _paginas.animateToPage(
      i,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Espacio espacio = _espacios[_actual];
    return Scaffold(
      backgroundColor: _fondo,
      body: SafeArea(
        child: Column(
          children: [
            // Barra superior
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recorrido virtual',
                          style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
                        ),
                        Text(
                          widget.propiedad.titulo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: colorPrimario,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.threesixty, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text('360°', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Espacios
            Expanded(
              child: PageView.builder(
                controller: _paginas,
                itemCount: _espacios.length,
                onPageChanged: (i) => setState(() => _actual = i),
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: FotoPropiedad(
                      espacio: _espacios[i],
                      paleta: widget.propiedad.paleta,
                    ),
                  ),
                ),
              ),
            ),

            // Nombre del espacio y flechas
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  _Flecha(
                    icono: Icons.chevron_left,
                    activa: _actual > 0,
                    onTap: () => _ir(_actual - 1),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(espacio.icono, color: Colors.white, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              espacio.nombre,
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_actual + 1} de ${_espacios.length} · desliza para recorrer',
                          style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                  _Flecha(
                    icono: Icons.chevron_right,
                    activa: _actual < _espacios.length - 1,
                    onTap: () => _ir(_actual + 1),
                  ),
                ],
              ),
            ),

            // Miniaturas
            SizedBox(
              height: 86,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                itemCount: _espacios.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final bool activa = i == _actual;
                  return GestureDetector(
                    onTap: () => _ir(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 84,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: activa ? colorPrimario : Colors.transparent,
                          width: 2.5,
                        ),
                      ),
                      child: Opacity(
                        opacity: activa ? 1 : 0.55,
                        child: FotoPropiedad(
                          espacio: _espacios[i],
                          paleta: widget.propiedad.paleta,
                          radio: BorderRadius.circular(9),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Flecha extends StatelessWidget {
  final IconData icono;
  final bool activa;
  final VoidCallback onTap;
  const _Flecha({required this.icono, required this.activa, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: activa ? const Color(0x26FFFFFF) : Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: activa ? onTap : null,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icono, color: activa ? Colors.white : const Color(0x33FFFFFF), size: 28),
        ),
      ),
    );
  }
}
