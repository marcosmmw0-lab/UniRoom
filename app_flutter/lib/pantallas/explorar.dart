import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import 'busqueda.dart';
import 'renta_compartida.dart';

// ------------------------------------------------------------
// PANTALLA: EXPLORAR (Inicio) — basada en el diseño conceptual
// ------------------------------------------------------------
class PantallaExplorar extends StatelessWidget {
  const PantallaExplorar({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final List<Propiedad> recomendadas = estado.recomendadas();
        final List<Propiedad> nuevas = estado.publicacionesNuevas();

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _Encabezado()), // sin const: se redibuja al cambiar de universidad
            SliverToBoxAdapter(
              child: TituloSeccion(
                titulo: 'Recomendados para ti',
                accion: 'Ver todo',
                onAccion: () => irA(context, const PantallaBusqueda()),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 318,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: recomendadas.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (context, i) => SizedBox(
                    width: 292,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: TarjetaPropiedad(propiedad: recomendadas[i]),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _BannerRoomies()),
            const SliverToBoxAdapter(
              child: TituloSeccion(titulo: 'Publicaciones nuevas'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TarjetaPropiedadCompacta(propiedad: nuevas[i]),
                  ),
                  childCount: nuevas.length,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ------------------------------------------------------------
// ENCABEZADO MORADO: saludo, universidad, buscador y categorías
// ------------------------------------------------------------
class _Encabezado extends StatelessWidget {
  const _Encabezado();

  @override
  Widget build(BuildContext context) {
    final String nombre = estado.usuarioActual?.nombre ?? 'estudiante';
    final Universidad uni = estado.universidadActual;

    return Container(
      decoration: const BoxDecoration(
        color: colorPrimario,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hola, $nombre 👋',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Universidad de referencia para calcular distancias
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => mostrarSelectorUniversidad(context),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.location_on_outlined, color: Color(0xCCFFFFFF), size: 16),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    'Cerca de ${uni.siglas} · ${uni.campus}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13.5),
                                  ),
                                ),
                                const Icon(Icons.expand_more, color: Color(0xCCFFFFFF), size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: const Color(0x26FFFFFF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.notifications_none, color: Colors.white),
                      onPressed: () => mostrarMensaje(context, 'No tienes notificaciones nuevas'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Buscador
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => irA(context, const PantallaBusqueda(enfocarTexto: true)),
                  child: SizedBox(
                    height: 50,
                    child: Row(
                      children: [
                        const SizedBox(width: 14),
                        const Icon(Icons.search, color: colorTextoSecundario),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Buscar por zona o universidad...',
                            style: TextStyle(color: colorTextoSecundario, fontSize: 15),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.tune, color: colorPrimario),
                          onPressed: () => irA(context, const PantallaBusqueda(abrirFiltros: true)),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // Categorías
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (final Categoria c in Categoria.values)
                    _BotonCategoria(
                      categoria: c,
                      onTap: () => irA(context, PantallaBusqueda(categoriaInicial: c)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotonCategoria extends StatelessWidget {
  final Categoria categoria;
  final VoidCallback onTap;
  const _BotonCategoria({required this.categoria, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: Icon(categoria.icono, color: colorPrimario, size: 27),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                categoria.plural,
                maxLines: 1,
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// BANNER: Renta compartida (propuesta 05)
// ------------------------------------------------------------
class _BannerRoomies extends StatelessWidget {
  const _BannerRoomies();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
      child: Material(
        color: colorClaro,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            if (estado.miRentaCompartida != null) {
              irA(context, const PantallaRentaCompartida());
            } else {
              irA(context, const PantallaBusqueda(soloCompartida: true));
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: colorPrimario,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.groups_outlined, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        estado.miRentaCompartida != null
                            ? 'Tu renta compartida'
                            : '¿Rentas con roomies?',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15.5,
                          color: colorTexto,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        estado.miRentaCompartida != null
                            ? 'Revisa gastos y quién le debe a quién.'
                            : 'Divide la renta y los gastos sin complicaciones.',
                        style: const TextStyle(fontSize: 13, color: colorTextoSecundario),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: colorPrimario),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
