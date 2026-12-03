import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import 'bienvenida.dart';
import 'inicio_sesion.dart';
import 'publicar.dart';
import 'registro.dart';
import 'renta_compartida.dart';

// ------------------------------------------------------------
// PANTALLA: PERFIL
// ------------------------------------------------------------
class PantallaPerfil extends StatelessWidget {
  const PantallaPerfil({super.key});

  void _cerrarSesion(BuildContext context) {
    estado.cerrarSesion();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PantallaBienvenida()),
      (ruta) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final Usuario? u = estado.usuarioActual;
        if (u == null) return const _PerfilInvitado();

        final Universidad? uni =
            u.universidadId == null ? null : estado.universidadPorId(u.universidadId!);

        return Scaffold(
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              // Encabezado
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [colorDegradado, Colors.white],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    child: Column(
                      children: [
                        AvatarIniciales(
                          iniciales: u.iniciales,
                          radio: 44,
                          fondo: colorPrimario,
                          colorTextoAvatar: Colors.white,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                u.nombreCompleto,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                              ),
                            ),
                            if (u.verificado) ...[
                              const SizedBox(width: 6),
                              const Icon(Icons.verified, color: colorPrimario, size: 20),
                            ],
                          ],
                        ),
                        Text(u.correo, style: const TextStyle(color: colorTextoSecundario)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          alignment: WrapAlignment.center,
                          children: [
                            _Etiqueta(
                              icono: u.tipo == TipoUsuario.estudiante
                                  ? Icons.school_outlined
                                  : Icons.key_outlined,
                              texto: u.tipo == TipoUsuario.estudiante ? 'Estudiante' : 'Rentador',
                            ),
                            if (uni != null) _Etiqueta(icono: Icons.location_city, texto: uni.siglas),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Números
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Row(
                  children: [
                    _Numero(valor: estado.propiedadesGuardadas.length, etiqueta: 'Guardados'),
                    const SizedBox(width: 10),
                    _Numero(valor: estado.misConversaciones.length, etiqueta: 'Chats'),
                    const SizedBox(width: 10),
                    _Numero(valor: estado.misPagos.length, etiqueta: 'Pagos'),
                  ],
                ),
              ),

              const _Grupo('Mi vivienda'),
              _Opcion(
                icono: Icons.groups_outlined,
                titulo: 'Mi renta compartida',
                detalle: estado.miRentaCompartida == null ? null : '${estado.miRentaCompartida!.participantes.length} roomies',
                onTap: () => irA(context, const PantallaRentaCompartida()),
              ),
              _Opcion(
                icono: Icons.receipt_long_outlined,
                titulo: 'Historial de pagos',
                onTap: () => irA(context, const PantallaHistorialPagos()),
              ),
              _Opcion(
                icono: Icons.credit_card,
                titulo: 'Métodos de pago',
                onTap: () => _mostrarMetodos(context),
              ),
              _Opcion(
                icono: Icons.home_work_outlined,
                titulo: 'Mis publicaciones',
                detalle: '${estado.misPublicaciones.length}',
                onTap: () => irA(context, const PantallaMisPublicaciones()),
              ),

              const _Grupo('Preferencias'),
              _Opcion(
                icono: Icons.school_outlined,
                titulo: 'Universidad de referencia',
                detalle: estado.universidadActual.siglas,
                onTap: () => mostrarSelectorUniversidad(context),
              ),
              _Opcion(
                icono: Icons.notifications_none,
                titulo: 'Notificaciones',
                onTap: () => mostrarMensaje(context, 'Notificaciones activadas'),
              ),
              _Opcion(
                icono: Icons.help_outline,
                titulo: 'Ayuda y soporte',
                onTap: () => mostrarMensaje(context, 'Escríbenos a soporte@uniroom.mx'),
              ),
              _Opcion(
                icono: Icons.logout,
                titulo: 'Cerrar sesión',
                peligro: true,
                onTap: () => _cerrarSesion(context),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text('UniRoom v1.0', style: TextStyle(color: colorTextoSecundario, fontSize: 12)),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  void _mostrarMetodos(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text('Métodos de pago', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            ),
            for (final MetodoPago m in estado.metodosPago)
              ListTile(
                leading: Icon(m.icono, color: colorPrimario),
                title: Text(m.descripcion, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: m.id == 1
                    ? const Text('Predeterminado',
                        style: TextStyle(color: colorPrimario, fontWeight: FontWeight.w700, fontSize: 12))
                    : null,
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _PerfilInvitado extends StatelessWidget {
  const _PerfilInvitado();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const LogoUniRoom(),
                const SizedBox(height: 20),
                const Text(
                  'Estás navegando como invitado',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Crea tu cuenta para chatear con rentadores, pagar de forma segura y dividir la renta con tus roomies.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorTextoSecundario, fontSize: 15, height: 1.4),
                ),
                const SizedBox(height: 26),
                BotonUniRoom(
                  texto: 'Crear cuenta',
                  tipo: TipoBoton.principal,
                  onPressed: () => irA(context, const PantallaRegistro()),
                ),
                const SizedBox(height: 12),
                BotonUniRoom(
                  texto: 'Iniciar sesión',
                  tipo: TipoBoton.secundario,
                  onPressed: () => irA(context, const PantallaInicioSesion(volverAlTerminar: true)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final IconData icono;
  final String texto;
  const _Etiqueta({required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: colorClaro, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 15, color: colorPrimario),
          const SizedBox(width: 5),
          Text(texto, style: const TextStyle(color: colorPrimario, fontWeight: FontWeight.w700, fontSize: 12.5)),
        ],
      ),
    );
  }
}

class _Numero extends StatelessWidget {
  final int valor;
  final String etiqueta;
  const _Numero({required this.valor, required this.etiqueta});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(color: colorFondo, borderRadius: BorderRadius.circular(14)),
        child: Column(
          children: [
            Text('$valor',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: colorPrimario)),
            Text(etiqueta, style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario)),
          ],
        ),
      ),
    );
  }
}

class _Grupo extends StatelessWidget {
  final String texto;
  const _Grupo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 6),
      child: Text(
        texto.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w800,
          color: colorTextoSecundario,
        ),
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? detalle;
  final bool peligro;
  final VoidCallback onTap;

  const _Opcion({
    required this.icono,
    required this.titulo,
    required this.onTap,
    this.detalle,
    this.peligro = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color color = peligro ? colorError : colorTexto;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: peligro ? const Color(0xFFFFECEC) : colorClaro,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icono, color: peligro ? colorError : colorPrimario, size: 21),
      ),
      title: Text(titulo, style: TextStyle(fontWeight: FontWeight.w600, color: color)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (detalle != null)
            Text(detalle!, style: const TextStyle(color: colorTextoSecundario)),
          if (!peligro) const Icon(Icons.chevron_right, color: colorTextoSecundario),
        ],
      ),
      onTap: onTap,
    );
  }
}

// ------------------------------------------------------------
// PANTALLA: HISTORIAL DE PAGOS
// ------------------------------------------------------------
class PantallaHistorialPagos extends StatelessWidget {
  const PantallaHistorialPagos({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Pago> pagos = estado.misPagos;
    final double total = pagos.fold(0.0, (s, p) => s + p.monto);
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de pagos')),
      body: pagos.isEmpty
          ? const EstadoVacio(
              icono: Icons.receipt_long_outlined,
              titulo: 'Sin pagos todavía',
              mensaje: 'Aquí verás tus pagos de renta y depósitos hechos en UniRoom.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Tarjeta(
                  color: colorFondo,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text('Total pagado', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Text(
                        formatoPrecio(total),
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: colorPrimario),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (final Pago pago in pagos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Tarjeta(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: colorClaro,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.home_outlined, color: colorPrimario),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(pago.concepto, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text(
                                  estado.propiedadPorId(pago.propiedadId).titulo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario),
                                ),
                                Text(
                                  '${formatoFecha(pago.fecha)} · ${pago.metodo}',
                                  style: const TextStyle(fontSize: 12, color: colorTextoSecundario),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(formatoPrecio(pago.monto),
                                  style: const TextStyle(fontWeight: FontWeight.w800)),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: pago.estado == 'completado'
                                      ? const Color(0xFFEAF7EF)
                                      : const Color(0xFFFFF3D6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  pago.estado == 'completado' ? 'Pagado' : 'Pendiente',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: pago.estado == 'completado'
                                        ? colorPrecio
                                        : const Color(0xFFB07A10),
                                  ),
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
    );
  }
}

// ------------------------------------------------------------
// PANTALLA: MIS PUBLICACIONES (para rentadores)
// ------------------------------------------------------------
class PantallaMisPublicaciones extends StatelessWidget {
  const PantallaMisPublicaciones({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final List<Propiedad> mias = estado.misPublicaciones;
        return Scaffold(
          appBar: AppBar(title: const Text('Mis publicaciones')),
          floatingActionButton: FloatingActionButton(
            backgroundColor: colorPrimario,
            foregroundColor: Colors.white,
            onPressed: () => irA(context, const PantallaPublicar()),
            child: const Icon(Icons.add),
          ),
          body: mias.isEmpty
              ? EstadoVacio(
                  icono: Icons.home_work_outlined,
                  titulo: 'No has publicado nada',
                  mensaje: 'Publica tu departamento, casa o habitación y recibe mensajes de estudiantes.',
                  textoBoton: 'Publicar propiedad',
                  onBoton: () => irA(context, const PantallaPublicar()),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                  itemCount: mias.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final Propiedad p = mias[i];
                    return Opacity(
                      opacity: p.disponible ? 1 : 0.6,
                      child: TarjetaPropiedadCompacta(
                        propiedad: p,
                        accion: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Switch(
                              value: p.disponible,
                              onChanged: (_) => estado.alternarDisponible(p),
                            ),
                            Text(
                              p.disponible ? 'Visible' : 'Oculta',
                              style: const TextStyle(fontSize: 11, color: colorTextoSecundario),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
