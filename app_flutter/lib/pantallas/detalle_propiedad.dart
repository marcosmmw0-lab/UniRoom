import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import '../widgets/foto_propiedad.dart';
import 'chat.dart';
import 'inicio_sesion.dart';
import 'pago.dart';
import 'recorrido_virtual.dart';
import 'renta_compartida.dart';

// ------------------------------------------------------------
// PANTALLA: DETALLE DE PROPIEDAD
// ------------------------------------------------------------
class PantallaDetallePropiedad extends StatefulWidget {
  final Propiedad propiedad;
  const PantallaDetallePropiedad({super.key, required this.propiedad});

  @override
  State<PantallaDetallePropiedad> createState() => _PantallaDetallePropiedadState();
}

class _PantallaDetallePropiedadState extends State<PantallaDetallePropiedad> {
  int _foto = 0;

  Propiedad get p => widget.propiedad;

  bool get _esMia => estado.usuarioActual?.id == p.rentadorId;

  Future<void> _contactar() async {
    if (!await requiereCuenta(context, 'contactar al rentador')) return;
    if (!mounted) return;
    if (_esMia) {
      mostrarMensaje(context, 'Esta es tu propia publicación');
      return;
    }
    final conversacion = estado.abrirConversacion(p);
    irA(context, PantallaChat(conversacion: conversacion));
  }

  Future<void> _rentar() async {
    if (!await requiereCuenta(context, 'rentar esta propiedad')) return;
    if (!mounted) return;
    if (_esMia) {
      mostrarMensaje(context, 'Esta es tu propia publicación');
      return;
    }
    irA(context, PantallaPago(propiedad: p));
  }

  Future<void> _agendarVisita() async {
    if (!await requiereCuenta(context, 'agendar una visita')) return;
    if (!mounted) return;
    final DateTime hoy = DateTime.now();
    final DateTime? dia = await showDatePicker(
      context: context,
      initialDate: hoy.add(const Duration(days: 1)),
      firstDate: hoy,
      lastDate: hoy.add(const Duration(days: 60)),
      helpText: 'Elige el día de la visita',
    );
    if (dia == null || !mounted) return;
    final TimeOfDay? hora = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 17, minute: 0),
      helpText: 'Elige la hora',
    );
    if (hora == null || !mounted) return;
    final DateTime fecha = DateTime(dia.year, dia.month, dia.day, hora.hour, hora.minute);
    estado.agendarVisita(p, fecha);
    mostrarMensaje(
      context,
      'Visita solicitada: ${formatoFecha(fecha)}, ${formatoHora(fecha)}. Te avisaremos en Mensajes.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final Usuario rentador = estado.usuarioPorId(p.rentadorId);
    final List<Universidad> cercanas = estado.universidadesCercanas(p);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: _BotonCircular(
                icono: Icons.arrow_back,
                onTap: () => Navigator.pop(context),
              ),
            ),
            actions: [
              BotonFavorito(propiedadId: p.id, tamano: 40),
              const SizedBox(width: 8),
              _BotonCircular(
                icono: Icons.share_outlined,
                onTap: () => mostrarMensaje(context, 'Enlace copiado para compartir'),
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    itemCount: p.espacios.length,
                    onPageChanged: (i) => setState(() => _foto = i),
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () => irA(context, PantallaRecorridoVirtual(propiedad: p, inicial: i)),
                      child: FotoPropiedad(espacio: p.espacios[i], paleta: p.paleta),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (int i = 0; i < p.espacios.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: i == _foto ? 20 : 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: i == _foto ? Colors.white : const Color(0x99FFFFFF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: 14,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0x99000000),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${p.espacios[_foto].nombre} · ${_foto + 1}/${p.espacios.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: colorClaro,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(p.categoria.icono, size: 15, color: colorPrimario),
                            const SizedBox(width: 5),
                            Text(
                              p.categoria.singular,
                              style: const TextStyle(
                                color: colorPrimario,
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Calificacion(propiedad: p),
                      if (p.numResenas > 0)
                        Text(
                          '  (${p.numResenas} reseñas)',
                          style: const TextStyle(color: colorTextoSecundario, fontSize: 13),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    p.titulo,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                      color: colorTexto,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 17, color: colorTextoSecundario),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${p.direccion}, ${p.colonia}, ${p.ciudad}, ${p.entidad}',
                          style: const TextStyle(color: colorTextoSecundario, fontSize: 13.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _CajaDato(icono: Icons.bed_outlined, valor: '${p.habitaciones}', etiqueta: 'Recámaras'),
                      const SizedBox(width: 10),
                      _CajaDato(icono: Icons.bathtub_outlined, valor: '${p.banos}', etiqueta: 'Baños'),
                      const SizedBox(width: 10),
                      _CajaDato(icono: Icons.square_foot, valor: '${p.metros2}', etiqueta: 'm²'),
                      const SizedBox(width: 10),
                      _CajaDato(
                        icono: Icons.chair_outlined,
                        valor: p.amueblado ? 'Sí' : 'No',
                        etiqueta: 'Amueblado',
                      ),
                    ],
                  ),

                  // ---------- Distancia a universidades ----------
                  const _Subtitulo('Distancia a universidades'),
                  Tarjeta(
                    color: colorFondo,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: cercanas.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Text('No hay universidades registradas cerca.'),
                          )
                        : Column(
                            children: [
                              for (final Universidad u in cercanas)
                                _FilaDistancia(
                                  universidad: u,
                                  km: estado.distanciaA(p, u),
                                  esLaMia: u.id == estado.universidadSeleccionadaId,
                                ),
                            ],
                          ),
                  ),

                  // ---------- Recorrido virtual ----------
                  const SizedBox(height: 16),
                  Material(
                    borderRadius: BorderRadius.circular(18),
                    clipBehavior: Clip.antiAlias,
                    child: Ink(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [colorPrimario, Color(0xFF7E63E0)],
                        ),
                      ),
                      child: InkWell(
                        onTap: () => irA(context, PantallaRecorridoVirtual(propiedad: p)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0x33FFFFFF),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.threesixty, color: Colors.white, size: 28),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Recorrido virtual',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      'Explora ${p.espacios.length} espacios antes de visitarla',
                                      style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.play_circle_fill, color: Colors.white, size: 34),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ---------- Descripción ----------
                  const _Subtitulo('Descripción'),
                  Text(
                    p.descripcion,
                    style: const TextStyle(fontSize: 15, height: 1.5, color: colorTextoSecundario),
                  ),

                  // ---------- Servicios ----------
                  const _Subtitulo('Servicios incluidos'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final String s in p.servicios)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colorBorde),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(iconoServicio(s), size: 17, color: colorPrimario),
                              const SizedBox(width: 6),
                              Text(s, style: const TextStyle(fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                    ],
                  ),

                  // ---------- Renta compartida ----------
                  if (p.aceptaCompartida && p.maxRoomies > 1) ...[
                    const _Subtitulo('Renta compartida'),
                    Tarjeta(
                      child: Row(
                        children: [
                          const Icon(Icons.groups_outlined, color: colorPrimario, size: 30),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hasta ${p.maxRoomies} roomies',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                ),
                                Text(
                                  'Desde ${formatoPrecio(p.precioMensual / p.maxRoomies)} al mes por persona',
                                  style: const TextStyle(color: colorTextoSecundario, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => irA(context, PantallaRentaCompartida(propiedad: p)),
                            child: const Text('Calcular'),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // ---------- Rentador ----------
                  const _Subtitulo('Rentador'),
                  Tarjeta(
                    child: Row(
                      children: [
                        AvatarIniciales(iniciales: rentador.iniciales, radio: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rentador.nombreCompleto,
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    rentador.verificado ? Icons.verified : Icons.person_outline,
                                    size: 15,
                                    color: rentador.verificado ? colorPrimario : colorTextoSecundario,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    rentador.verificado ? 'Identidad verificada' : 'Sin verificar',
                                    style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: _contactar,
                          icon: const Icon(Icons.chat_bubble_outline),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  BotonUniRoom(
                    texto: 'Agendar visita',
                    tipo: TipoBoton.secundario,
                    icono: Icons.calendar_month_outlined,
                    onPressed: _agendarVisita,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.verified_user_outlined, color: colorPrecio, size: 20),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Paga seguro dentro de UniRoom: el dinero se libera al rentador hasta que te mudes.',
                          style: TextStyle(fontSize: 12.5, color: colorTextoSecundario, height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: colorBorde)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PrecioTexto(propiedad: p, tamano: 20),
                      Text(
                        'Depósito ${formatoPrecio(p.deposito)}',
                        style: const TextStyle(fontSize: 12, color: colorTextoSecundario),
                      ),
                    ],
                  ),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(52, 52),
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: _contactar,
                  child: const Icon(Icons.chat_bubble_outline),
                ),
                const SizedBox(width: 10),
                FilledButton(
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                  ),
                  onPressed: _rentar,
                  child: const Text('Rentar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonCircular extends StatelessWidget {
  final IconData icono;
  final VoidCallback onTap;
  const _BotonCircular({required this.icono, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 1,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icono, color: colorTexto, size: 21),
        ),
      ),
    );
  }
}

class _Subtitulo extends StatelessWidget {
  final String texto;
  const _Subtitulo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: colorTexto),
      ),
    );
  }
}

class _CajaDato extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;
  const _CajaDato({required this.icono, required this.valor, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: colorFondo,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icono, color: colorPrimario, size: 22),
            const SizedBox(height: 4),
            Text(valor, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            Text(
              etiqueta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: colorTextoSecundario),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaDistancia extends StatelessWidget {
  final Universidad universidad;
  final double km;
  final bool esLaMia;
  const _FilaDistancia({required this.universidad, required this.km, required this.esLaMia});

  @override
  Widget build(BuildContext context) {
    final int minutos = minutosCaminando(km);
    final String tiempo = minutos <= 40
        ? '$minutos min a pie'
        : '${(km / 25 * 60).round() + 5} min en transporte';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(
            Icons.school_outlined,
            color: esLaMia ? colorPrimario : colorTextoSecundario,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${universidad.siglas} · ${universidad.campus}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: esLaMia ? colorPrimario : colorTexto,
                  ),
                ),
                Text(tiempo, style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario)),
              ],
            ),
          ),
          Text(
            formatoDistancia(km),
            style: const TextStyle(fontWeight: FontWeight.w800, color: colorTexto),
          ),
        ],
      ),
    );
  }
}
