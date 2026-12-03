import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../tema.dart';
import '../utilidades.dart';
import 'explorar.dart';
import 'guardados.dart';
import 'inicio_sesion.dart';
import 'mensajes.dart';
import 'perfil.dart';
import 'publicar.dart';

// ------------------------------------------------------------
// PANTALLA PRINCIPAL con barra inferior
// Inicio · Guardados · (+) Publicar · Mensajes · Perfil
// ------------------------------------------------------------
class PantallaPrincipal extends StatefulWidget {
  final int indiceInicial;
  const PantallaPrincipal({super.key, this.indiceInicial = 0});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  late int _indice = widget.indiceInicial;

  void _cambiar(int indice) => setState(() => _indice = indice);

  Future<void> _publicar() async {
    final bool conCuenta = await requiereCuenta(context, 'publicar una propiedad');
    if (!conCuenta || !mounted) return;
    irA(context, const PantallaPublicar());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indice,
        children: [
          const PantallaExplorar(),
          PantallaGuardados(onExplorar: () => _cambiar(0)),
          const PantallaMensajes(),
          const PantallaPerfil(),
        ],
      ),
      bottomNavigationBar: _BarraInferior(
        indice: _indice,
        onCambiar: _cambiar,
        onPublicar: _publicar,
      ),
    );
  }
}

class _BarraInferior extends StatelessWidget {
  final int indice;
  final ValueChanged<int> onCambiar;
  final VoidCallback onPublicar;

  const _BarraInferior({
    required this.indice,
    required this.onCambiar,
    required this.onPublicar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, -2)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 66,
          child: ListenableBuilder(
            listenable: estado,
            builder: (context, _) {
              final int sinLeer = estado.totalNoLeidos;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _ItemBarra(
                    icono: Icons.home_outlined,
                    iconoActivo: Icons.home_rounded,
                    etiqueta: 'Inicio',
                    activo: indice == 0,
                    onTap: () => onCambiar(0),
                  ),
                  _ItemBarra(
                    icono: Icons.favorite_border,
                    iconoActivo: Icons.favorite,
                    etiqueta: 'Guardados',
                    activo: indice == 1,
                    onTap: () => onCambiar(1),
                  ),
                  // Botón central para publicar
                  Tooltip(
                    message: 'Publicar propiedad',
                    child: Material(
                      color: colorPrimario,
                      shape: const CircleBorder(),
                      elevation: 4,
                      shadowColor: const Color(0x665B3FC4),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onPublicar,
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(Icons.add, color: Colors.white, size: 30),
                        ),
                      ),
                    ),
                  ),
                  _ItemBarra(
                    icono: Icons.chat_bubble_outline,
                    iconoActivo: Icons.chat_bubble,
                    etiqueta: 'Mensajes',
                    activo: indice == 2,
                    insignia: sinLeer,
                    onTap: () => onCambiar(2),
                  ),
                  _ItemBarra(
                    icono: Icons.person_outline,
                    iconoActivo: Icons.person,
                    etiqueta: 'Perfil',
                    activo: indice == 3,
                    onTap: () => onCambiar(3),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ItemBarra extends StatelessWidget {
  final IconData icono;
  final IconData iconoActivo;
  final String etiqueta;
  final bool activo;
  final int insignia;
  final VoidCallback onTap;

  const _ItemBarra({
    required this.icono,
    required this.iconoActivo,
    required this.etiqueta,
    required this.activo,
    required this.onTap,
    this.insignia = 0,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = activo ? colorPrimario : colorTextoSecundario;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Badge(
              isLabelVisible: insignia > 0,
              label: Text('$insignia'),
              child: Icon(activo ? iconoActivo : icono, color: color, size: 26),
            ),
            const SizedBox(height: 3),
            Text(
              etiqueta,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
