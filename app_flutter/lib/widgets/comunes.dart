import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../pantallas/detalle_propiedad.dart';
import '../tema.dart';
import '../utilidades.dart';
import 'foto_propiedad.dart';

// ------------------------------------------------------------
// LOGO DE LA APLICACIÓN (igual al de la Tarea 7)
// ------------------------------------------------------------
class LogoUniRoom extends StatelessWidget {
  final double tamano;
  const LogoUniRoom({super.key, this.tamano = 84});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(tamano * 0.285),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E5B3FC4),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Icon(
        Icons.home_outlined,
        size: tamano * 0.57,
        color: colorPrimario,
      ),
    );
  }
}

// ------------------------------------------------------------
// BOTÓN (principal, secundario o de texto) — igual al de la Tarea 7
// ------------------------------------------------------------
enum TipoBoton { principal, secundario, texto }

class BotonUniRoom extends StatelessWidget {
  final String texto;
  final TipoBoton tipo;
  final VoidCallback? onPressed;
  final IconData? icono;
  final bool cargando;

  const BotonUniRoom({
    super.key,
    required this.texto,
    required this.tipo,
    required this.onPressed,
    this.icono,
    this.cargando = false,
  });

  @override
  Widget build(BuildContext context) {
    final Widget textoBoton = Text(
      texto,
      style: TextStyle(
        fontSize: 16,
        fontWeight: tipo == TipoBoton.texto ? FontWeight.w500 : FontWeight.w700,
      ),
    );

    Widget etiqueta = textoBoton;
    if (cargando) {
      etiqueta = const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
      );
    } else if (icono != null) {
      etiqueta = Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icono, size: 20), const SizedBox(width: 8), textoBoton],
      );
    }

    final RoundedRectangleBorder forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    switch (tipo) {
      case TipoBoton.principal:
        return SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colorPrimario,
              shape: forma,
            ),
            onPressed: cargando ? null : onPressed,
            child: etiqueta,
          ),
        );

      case TipoBoton.secundario:
        return SizedBox(
          width: double.infinity,
          height: 54,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: colorPrimario,
              side: const BorderSide(color: colorClaro, width: 2),
              shape: forma,
            ),
            onPressed: onPressed,
            child: etiqueta,
          ),
        );

      case TipoBoton.texto:
        return TextButton(
          style: TextButton.styleFrom(foregroundColor: colorTextoSecundario),
          onPressed: onPressed,
          child: etiqueta,
        );
    }
  }
}

// ------------------------------------------------------------
// AVATAR CON INICIALES
// ------------------------------------------------------------
class AvatarIniciales extends StatelessWidget {
  final String iniciales;
  final double radio;
  final bool enLinea;
  final Color fondo;
  final Color colorTextoAvatar;

  const AvatarIniciales({
    super.key,
    required this.iniciales,
    this.radio = 22,
    this.enLinea = false,
    this.fondo = colorClaro,
    this.colorTextoAvatar = colorPrimario,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: radio,
          backgroundColor: fondo,
          child: Text(
            iniciales,
            style: TextStyle(
              color: colorTextoAvatar,
              fontWeight: FontWeight.w800,
              fontSize: radio * 0.72,
            ),
          ),
        ),
        if (enLinea)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: radio * 0.6,
              height: radio * 0.6,
              decoration: BoxDecoration(
                color: colorPrecio,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------
// BOTÓN DE FAVORITO (corazón)
// ------------------------------------------------------------
class BotonFavorito extends StatelessWidget {
  final int propiedadId;
  final double tamano;
  final bool conFondo;

  const BotonFavorito({
    super.key,
    required this.propiedadId,
    this.tamano = 38,
    this.conFondo = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final bool favorito = estado.esFavorito(propiedadId);
        return Material(
          color: conFondo ? Colors.white : Colors.transparent,
          shape: const CircleBorder(),
          elevation: conFondo ? 1 : 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              estado.alternarFavorito(propiedadId);
              mostrarMensaje(
                context,
                favorito ? 'Se quitó de Guardados' : 'Guardado en favoritos ❤️',
              );
            },
            child: SizedBox(
              width: tamano,
              height: tamano,
              child: Center(
                child: Icon(
                  favorito ? Icons.favorite : Icons.favorite_border,
                  size: tamano * 0.55,
                  color: favorito ? colorError : colorTexto,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------
// DATO CON ÍCONO (2 hab · 1 baño · 55 m²)
// ------------------------------------------------------------
class DatoIcono extends StatelessWidget {
  final IconData icono;
  final String texto;
  const DatoIcono({super.key, required this.icono, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 16, color: colorTextoSecundario),
        const SizedBox(width: 4),
        Text(
          texto,
          style: const TextStyle(fontSize: 13, color: colorTextoSecundario),
        ),
      ],
    );
  }
}

class PrecioTexto extends StatelessWidget {
  final Propiedad propiedad;
  final double tamano;
  const PrecioTexto({super.key, required this.propiedad, this.tamano = 18});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: formatoPrecio(propiedad.precioMensual),
        style: TextStyle(
          fontSize: tamano,
          fontWeight: FontWeight.w800,
          color: colorPrecio,
        ),
        children: [
          TextSpan(
            text: propiedad.periodo,
            style: TextStyle(
              fontSize: tamano * 0.75,
              fontWeight: FontWeight.w500,
              color: colorTextoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

class Calificacion extends StatelessWidget {
  final Propiedad propiedad;
  const Calificacion({super.key, required this.propiedad});

  @override
  Widget build(BuildContext context) {
    if (propiedad.numResenas == 0) {
      return const Text(
        'Nuevo',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: colorPrimario,
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, size: 18, color: colorEstrella),
        const SizedBox(width: 2),
        Text(
          propiedad.calificacion.toStringAsFixed(1),
          style: const TextStyle(fontWeight: FontWeight.w700, color: colorTexto),
        ),
      ],
    );
  }
}

/// Etiqueta "1.2 km · UANL"
class EtiquetaDistancia extends StatelessWidget {
  final Propiedad propiedad;
  const EtiquetaDistancia({super.key, required this.propiedad});

  @override
  Widget build(BuildContext context) {
    final double km = estado.distanciaA(propiedad);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.school_outlined, size: 14, color: colorPrimario),
          const SizedBox(width: 4),
          Text(
            km > 99
                ? 'Lejos de ${estado.universidadActual.siglas}'
                : '${formatoDistancia(km)} · ${estado.universidadActual.siglas}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colorPrimario,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// TARJETA GRANDE DE PROPIEDAD ("Recomendados para ti")
// ------------------------------------------------------------
class TarjetaPropiedad extends StatelessWidget {
  final Propiedad propiedad;
  const TarjetaPropiedad({super.key, required this.propiedad});

  @override
  Widget build(BuildContext context) {
    final Propiedad p = propiedad;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => irA(context, PantallaDetallePropiedad(propiedad: p)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colorBorde),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 160,
                width: double.infinity,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: FotoPropiedad(
                        espacio: p.portada,
                        paleta: p.paleta,
                        radio: const BorderRadius.vertical(top: Radius.circular(17)),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: BotonFavorito(propiedadId: p.id),
                    ),
                    Positioned(
                      left: 10,
                      bottom: 10,
                      child: EtiquetaDistancia(propiedad: p),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: colorTexto,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${p.ciudad}, ${p.entidad}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13, color: colorTextoSecundario),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        DatoIcono(icono: Icons.bed_outlined, texto: '${p.habitaciones} hab'),
                        DatoIcono(
                          icono: Icons.bathtub_outlined,
                          texto: p.banos == 1 ? '1 baño' : '${p.banos} baños',
                        ),
                        DatoIcono(icono: Icons.square_foot, texto: '${p.metros2} m²'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: PrecioTexto(propiedad: p)),
                        Calificacion(propiedad: p),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// TARJETA COMPACTA ("Publicaciones nuevas", resultados, guardados)
// ------------------------------------------------------------
class TarjetaPropiedadCompacta extends StatelessWidget {
  final Propiedad propiedad;
  final Widget? accion;
  const TarjetaPropiedadCompacta({super.key, required this.propiedad, this.accion});

  @override
  Widget build(BuildContext context) {
    final Propiedad p = propiedad;
    final double km = estado.distanciaA(p);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => irA(context, PantallaDetallePropiedad(propiedad: p)),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorBorde),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 108,
                height: 96,
                child: FotoPropiedad(
                  espacio: p.portada,
                  paleta: p.paleta,
                  radio: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.categoria.singular.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 0.6,
                        fontWeight: FontWeight.w800,
                        color: colorPrimario,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: colorTexto,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      p.ubicacion,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      km > 99
                          ? 'Otra ciudad'
                          : '${formatoDistancia(km)} de ${estado.universidadActual.siglas}',
                      style: const TextStyle(fontSize: 12, color: colorTextoSecundario),
                    ),
                    const SizedBox(height: 4),
                    PrecioTexto(propiedad: p, tamano: 16),
                  ],
                ),
              ),
              accion ?? BotonFavorito(propiedadId: p.id, conFondo: false, tamano: 36),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// TÍTULO DE SECCIÓN
// ------------------------------------------------------------
class TituloSeccion extends StatelessWidget {
  final String titulo;
  final String? accion;
  final VoidCallback? onAccion;
  final EdgeInsets padding;

  const TituloSeccion({
    super.key,
    required this.titulo,
    this.accion,
    this.onAccion,
    this.padding = const EdgeInsets.fromLTRB(20, 22, 10, 10),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: colorTexto,
              ),
            ),
          ),
          if (accion != null)
            TextButton(
              onPressed: onAccion,
              child: Text(accion!, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// ESTADO VACÍO
// ------------------------------------------------------------
class EstadoVacio extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String mensaje;
  final String? textoBoton;
  final VoidCallback? onBoton;

  const EstadoVacio({
    super.key,
    required this.icono,
    required this.titulo,
    required this.mensaje,
    this.textoBoton,
    this.onBoton,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: const BoxDecoration(color: colorClaro, shape: BoxShape.circle),
              child: Icon(icono, size: 42, color: colorPrimario),
            ),
            const SizedBox(height: 18),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: colorTexto,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, height: 1.4, color: colorTextoSecundario),
            ),
            if (textoBoton != null) ...[
              const SizedBox(height: 22),
              BotonUniRoom(texto: textoBoton!, tipo: TipoBoton.principal, onPressed: onBoton),
            ],
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// TARJETA CON BORDE (contenedor de secciones)
// ------------------------------------------------------------
class Tarjeta extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color color;
  const Tarjeta({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorBorde),
      ),
      child: child,
    );
  }
}

// ------------------------------------------------------------
// CONTADOR (+ / -)
// ------------------------------------------------------------
class Contador extends StatelessWidget {
  final String etiqueta;
  final int valor;
  final int minimo;
  final int maximo;
  final ValueChanged<int> onCambiar;

  const Contador({
    super.key,
    required this.etiqueta,
    required this.valor,
    required this.onCambiar,
    this.minimo = 1,
    this.maximo = 10,
  });

  @override
  Widget build(BuildContext context) {
    Widget boton(IconData icono, bool activo, VoidCallback alTocar) {
      return Material(
        color: activo ? colorClaro : colorFondo,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: activo ? alTocar : null,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icono, size: 20, color: activo ? colorPrimario : colorBorde),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Text(
            etiqueta,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: colorTexto),
          ),
        ),
        boton(Icons.remove, valor > minimo, () => onCambiar(valor - 1)),
        SizedBox(
          width: 40,
          child: Text(
            '$valor',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: colorTexto),
          ),
        ),
        boton(Icons.add, valor < maximo, () => onCambiar(valor + 1)),
      ],
    );
  }
}

// ------------------------------------------------------------
// SELECTOR DE UNIVERSIDAD (hoja inferior)
// ------------------------------------------------------------
Future<int?> elegirUniversidad(BuildContext context, int? seleccionada) {
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    backgroundColor: Colors.white,
    builder: (context) {
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 4),
                child: Text(
                  'Elige tu universidad',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: colorTexto),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: Text(
                  'Calcularemos la distancia de cada propiedad a tu plantel.',
                  style: TextStyle(color: colorTextoSecundario),
                ),
              ),
              for (final Universidad u in estado.universidades)
                ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colorClaro,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.school_outlined, color: colorPrimario),
                  ),
                  title: Text(
                    '${u.siglas} · ${u.campus}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(u.ciudad),
                  trailing: u.id == seleccionada
                      ? const Icon(Icons.check_circle, color: colorPrimario)
                      : null,
                  onTap: () => Navigator.pop(context, u.id),
                ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    },
  );
}

Future<void> mostrarSelectorUniversidad(BuildContext context) async {
  final int? id = await elegirUniversidad(context, estado.universidadSeleccionadaId);
  if (id != null) estado.cambiarUniversidad(id);
}
