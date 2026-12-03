import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../widgets/comunes.dart';

// ------------------------------------------------------------
// PANTALLA: GUARDADOS (favoritos)
// ------------------------------------------------------------
class PantallaGuardados extends StatelessWidget {
  final VoidCallback onExplorar;
  const PantallaGuardados({super.key, required this.onExplorar});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final List<Propiedad> guardadas = estado.propiedadesGuardadas;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Guardados'),
            actions: [
              if (guardadas.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Text(
                      '${guardadas.length} ${guardadas.length == 1 ? 'propiedad' : 'propiedades'}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
            ],
          ),
          body: guardadas.isEmpty
              ? EstadoVacio(
                  icono: Icons.favorite_border,
                  titulo: 'Aún no guardas nada',
                  mensaje: 'Toca el corazón de una propiedad para guardarla y compararla después.',
                  textoBoton: 'Explorar propiedades',
                  onBoton: onExplorar,
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  itemCount: guardadas.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 16),
                  itemBuilder: (context, i) => TarjetaPropiedad(propiedad: guardadas[i]),
                ),
        );
      },
    );
  }
}
