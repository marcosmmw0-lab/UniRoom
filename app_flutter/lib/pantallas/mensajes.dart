import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import 'chat.dart';
import 'inicio_sesion.dart';

// ------------------------------------------------------------
// PANTALLA: MENSAJES (lista de conversaciones)
// ------------------------------------------------------------
class PantallaMensajes extends StatelessWidget {
  const PantallaMensajes({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final List<Conversacion> lista = estado.misConversaciones;
        return Scaffold(
          appBar: AppBar(title: const Text('Mensajes')),
          body: estado.esInvitado
              ? EstadoVacio(
                  icono: Icons.chat_bubble_outline,
                  titulo: 'Habla con los rentadores',
                  mensaje: 'Inicia sesión para chatear directamente con los dueños de las propiedades.',
                  textoBoton: 'Iniciar sesión',
                  onBoton: () => irA(context, const PantallaInicioSesion(volverAlTerminar: true)),
                )
              : lista.isEmpty
                  ? const EstadoVacio(
                      icono: Icons.forum_outlined,
                      titulo: 'Aún no tienes mensajes',
                      mensaje: 'Cuando contactes a un rentador, la conversación aparecerá aquí.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      itemCount: lista.length,
                      separatorBuilder: (_, __) => const Divider(indent: 84),
                      itemBuilder: (context, i) => _FilaConversacion(conversacion: lista[i]),
                    ),
        );
      },
    );
  }
}

class _FilaConversacion extends StatelessWidget {
  final Conversacion conversacion;
  const _FilaConversacion({required this.conversacion});

  @override
  Widget build(BuildContext context) {
    final Usuario otro = estado.otroParticipante(conversacion);
    final Propiedad p = estado.propiedadPorId(conversacion.propiedadId);
    final Mensaje ultimo = conversacion.ultimo!;
    final int sinLeer = estado.noLeidos(conversacion);
    final bool esMio = ultimo.remitenteId == estado.usuarioActual?.id;
    final DateTime ahora = DateTime.now();
    final bool esHoy = ultimo.fecha.year == ahora.year &&
        ultimo.fecha.month == ahora.month &&
        ultimo.fecha.day == ahora.day;

    return InkWell(
      onTap: () => irA(context, PantallaChat(conversacion: conversacion)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Row(
          children: [
            AvatarIniciales(iniciales: otro.iniciales, radio: 26, enLinea: true),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          otro.nombreCorto,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                        ),
                      ),
                      Text(
                        esHoy ? formatoHora(ultimo.fecha) : formatoFecha(ultimo.fecha),
                        style: TextStyle(
                          fontSize: 12,
                          color: sinLeer > 0 ? colorPrimario : colorTextoSecundario,
                          fontWeight: sinLeer > 0 ? FontWeight.w700 : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12.5, color: colorPrimario, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${esMio ? 'Tú: ' : ''}${ultimo.contenido.replaceAll('\n', ' ')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: sinLeer > 0 ? colorTexto : colorTextoSecundario,
                            fontWeight: sinLeer > 0 ? FontWeight.w700 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (sinLeer > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: colorPrimario,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '$sinLeer',
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
