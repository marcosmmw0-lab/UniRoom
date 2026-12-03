import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import '../widgets/foto_propiedad.dart';
import 'detalle_propiedad.dart';

// ------------------------------------------------------------
// PANTALLA: CHAT CON EL RENTADOR (propuesta 03)
// Igual al diseño conceptual: propiedad arriba, burbujas
// grises (recibidas) y moradas (enviadas).
// ------------------------------------------------------------
class PantallaChat extends StatefulWidget {
  final Conversacion conversacion;
  const PantallaChat({super.key, required this.conversacion});

  @override
  State<PantallaChat> createState() => _PantallaChatState();
}

class _PantallaChatState extends State<PantallaChat> {
  final TextEditingController _texto = TextEditingController();
  final ScrollController _scroll = ScrollController();
  int _conteo = 0;

  Conversacion get c => widget.conversacion;

  @override
  void initState() {
    super.initState();
    _conteo = c.mensajes.length;
    estado.addListener(_alCambiar);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      estado.marcarLeidos(c);
      _bajar(animado: false);
    });
  }

  @override
  void dispose() {
    estado.removeListener(_alCambiar);
    _texto.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _alCambiar() {
    if (!mounted) return;
    if (c.mensajes.length != _conteo) {
      _conteo = c.mensajes.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        estado.marcarLeidos(c);
        _bajar();
      });
    }
  }

  void _bajar({bool animado = true}) {
    if (!_scroll.hasClients) return;
    final double fin = _scroll.position.maxScrollExtent;
    if (animado) {
      _scroll.animateTo(fin, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else {
      _scroll.jumpTo(fin);
    }
  }

  void _enviar([String? textoRapido]) {
    final String texto = textoRapido ?? _texto.text;
    if (texto.trim().isEmpty) return;
    estado.enviarMensaje(c, texto);
    if (textoRapido == null) _texto.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final Usuario otro = estado.otroParticipante(c);
        final Propiedad p = estado.propiedadPorId(c.propiedadId);
        final int miId = estado.usuarioActual?.id ?? -1;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            shape: const Border(bottom: BorderSide(color: colorBorde)),
            title: Row(
              children: [
                AvatarIniciales(iniciales: otro.iniciales, radio: 20, enLinea: true),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      otro.nombreCorto,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const Text(
                      'En línea',
                      style: TextStyle(fontSize: 12, color: colorPrecio, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.call_outlined),
                onPressed: () => mostrarMensaje(context, 'Llamando a ${otro.nombre}...'),
              ),
              IconButton(
                icon: const Icon(Icons.calendar_month_outlined),
                tooltip: 'Agendar visita',
                onPressed: () => _enviar('¿Podemos agendar una visita esta semana?'),
              ),
            ],
          ),
          body: Column(
            children: [
              // Propiedad de la que se habla
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => irA(context, PantallaDetallePropiedad(propiedad: p)),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colorBorde),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 64,
                            height: 48,
                            child: FotoPropiedad(
                              espacio: p.portada,
                              paleta: p.paleta,
                              radio: BorderRadius.circular(10),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  p.titulo,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text.rich(
                                  TextSpan(
                                    text: formatoPrecio(p.precioMensual),
                                    style: const TextStyle(
                                      color: colorPrimario,
                                      fontWeight: FontWeight.w800,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: p.periodo,
                                        style: const TextStyle(
                                          color: colorTextoSecundario,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: colorTextoSecundario),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Mensajes
              Expanded(
                child: c.mensajes.isEmpty
                    ? const EstadoVacio(
                        icono: Icons.waving_hand_outlined,
                        titulo: 'Inicia la conversación',
                        mensaje: 'Pregunta por disponibilidad, servicios o agenda una visita.',
                      )
                    : ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                        itemCount: c.mensajes.length,
                        itemBuilder: (context, i) {
                          final Mensaje m = c.mensajes[i];
                          return _Burbuja(mensaje: m, esMio: m.remitenteId == miId);
                        },
                      ),
              ),

              // Respuestas rápidas
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  children: [
                    for (final String r in const [
                      '¿Aún está disponible?',
                      '¿Qué servicios incluye?',
                      '¿Podemos agendar una visita?',
                      '¿Cuánto es el depósito?',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(r),
                          labelStyle: const TextStyle(color: colorPrimario, fontWeight: FontWeight.w600),
                          backgroundColor: colorClaro,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          onPressed: () => _enviar(r),
                        ),
                      ),
                  ],
                ),
              ),

              // Caja de texto
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 6, 10, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _texto,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          onSubmitted: (_) => _enviar(),
                          decoration: InputDecoration(
                            hintText: 'Escribe un mensaje...',
                            contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: BorderSide.none,
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(26),
                              borderSide: const BorderSide(color: colorPrimario),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: colorPrimario,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: _enviar,
                          child: const SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(Icons.send_rounded, color: Colors.white, size: 22),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Burbuja extends StatelessWidget {
  final Mensaje mensaje;
  final bool esMio;
  const _Burbuja({required this.mensaje, required this.esMio});

  @override
  Widget build(BuildContext context) {
    final double ancho = MediaQuery.of(context).size.width * 0.72;
    final Color colorLetra = esMio ? Colors.white : colorTexto;
    return Align(
      alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: ancho),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            color: esMio ? colorPrimario : colorBurbuja,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(esMio ? 18 : 4),
              bottomRight: Radius.circular(esMio ? 4 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: esMio ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Text(
                mensaje.contenido,
                style: TextStyle(color: colorLetra, fontSize: 15, height: 1.35),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatoHora(mensaje.fecha),
                    style: TextStyle(
                      fontSize: 10.5,
                      color: esMio ? const Color(0xCCFFFFFF) : colorTextoSecundario,
                    ),
                  ),
                  if (esMio) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.done_all, size: 14, color: Color(0xCCFFFFFF)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
