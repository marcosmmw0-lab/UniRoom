import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import '../widgets/foto_propiedad.dart';
import 'chat.dart';

// ------------------------------------------------------------
// PANTALLA: PAGO DIGITAL SEGURO (propuesta 02) — "Acción"
// ------------------------------------------------------------
class PantallaPago extends StatefulWidget {
  final Propiedad propiedad;

  /// Número de roomies entre los que se divide (1 = renta individual).
  final int roomies;

  const PantallaPago({super.key, required this.propiedad, this.roomies = 1});

  @override
  State<PantallaPago> createState() => _PantallaPagoState();
}

class _PantallaPagoState extends State<PantallaPago> {
  bool _incluirDeposito = true;
  int _metodoId = 1;
  bool _procesando = false;

  Propiedad get p => widget.propiedad;

  double get _renta => p.precioMensual / widget.roomies;
  double get _deposito => p.deposito / widget.roomies;
  double get _total => _renta + (_incluirDeposito ? _deposito : 0);

  Future<void> _pagar() async {
    setState(() => _procesando = true);
    await Future<void>.delayed(const Duration(milliseconds: 1600));
    if (!mounted) return;
    final MetodoPago metodo = estado.metodosPago.firstWhere((m) => m.id == _metodoId);
    final Pago pago = estado.registrarPago(
      propiedad: p,
      concepto: _incluirDeposito ? 'Primer mes + depósito' : 'Primer mes de renta',
      monto: _total,
      metodo: metodo,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => PantallaPagoExitoso(pago: pago, propiedad: p)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pago seguro')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          // Resumen de la propiedad
          Tarjeta(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 64,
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
                      Text(p.titulo, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                      Text(p.ubicacion, style: const TextStyle(color: colorTextoSecundario, fontSize: 13)),
                      const SizedBox(height: 2),
                      Text(
                        'Rentador: ${estado.usuarioPorId(p.rentadorId).nombreCorto}',
                        style: const TextStyle(color: colorTextoSecundario, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const _Titulo('Resumen'),
          Tarjeta(
            child: Column(
              children: [
                if (widget.roomies > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        const Icon(Icons.groups_outlined, color: colorPrimario, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Pagas tu parte: 1 de ${widget.roomies} roomies',
                            style: const TextStyle(color: colorPrimario, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                _FilaMonto(concepto: 'Primer mes de renta', monto: _renta),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: _incluirDeposito,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      onChanged: (v) => setState(() => _incluirDeposito = v ?? false),
                    ),
                    const SizedBox(width: 4),
                    const Expanded(
                      child: Text('Depósito de garantía', style: TextStyle(color: colorTextoSecundario)),
                    ),
                    Text(
                      formatoPrecio(_deposito),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: _incluirDeposito ? colorTexto : colorBorde,
                        decoration: _incluirDeposito ? null : TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const _FilaMonto(concepto: 'Comisión UniRoom', monto: 0, textoMonto: 'Gratis'),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Total a pagar',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                    Text(
                      formatoPrecio(_total),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        color: colorPrimario,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const _Titulo('Método de pago'),
          for (final MetodoPago m in estado.metodosPago)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _OpcionMetodo(
                metodo: m,
                seleccionado: m.id == _metodoId,
                onTap: () => setState(() => _metodoId = m.id),
              ),
            ),
          TextButton.icon(
            onPressed: () => mostrarMensaje(context, 'Agregar tarjeta: disponible al conectar la pasarela de pagos'),
            icon: const Icon(Icons.add),
            label: const Text('Agregar otra tarjeta'),
          ),
          const SizedBox(height: 8),
          Tarjeta(
            color: const Color(0xFFEAF7EF),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.verified_user_outlined, color: colorPrecio),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Tu dinero está protegido. UniRoom lo guarda y lo libera al rentador '
                    '48 horas después de que te mudes. Si algo no coincide con el anuncio, '
                    'te lo devolvemos.',
                    style: TextStyle(fontSize: 13, height: 1.4, color: Color(0xFF24613E)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: BotonUniRoom(
            texto: 'Pagar ${formatoPrecio(_total)}',
            tipo: TipoBoton.principal,
            icono: Icons.lock_outline,
            cargando: _procesando,
            onPressed: _pagar,
          ),
        ),
      ),
    );
  }
}

class _Titulo extends StatelessWidget {
  final String texto;
  const _Titulo(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Text(texto, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
    );
  }
}

class _FilaMonto extends StatelessWidget {
  final String concepto;
  final double monto;
  final String? textoMonto;
  const _FilaMonto({required this.concepto, required this.monto, this.textoMonto});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(concepto, style: const TextStyle(color: colorTextoSecundario))),
        Text(
          textoMonto ?? formatoPrecio(monto),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: textoMonto != null ? colorPrecio : colorTexto,
          ),
        ),
      ],
    );
  }
}

class _OpcionMetodo extends StatelessWidget {
  final MetodoPago metodo;
  final bool seleccionado;
  final VoidCallback onTap;
  const _OpcionMetodo({required this.metodo, required this.seleccionado, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final String detalle = switch (metodo.tipo) {
      'tarjeta' => 'Pago inmediato',
      'spei' => 'Se acredita en minutos · CLABE única',
      _ => 'Paga en tienda con tu referencia',
    };
    return Material(
      color: seleccionado ? colorClaro : Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: seleccionado ? colorPrimario : colorBorde,
              width: seleccionado ? 2 : 1.2,
            ),
          ),
          child: Row(
            children: [
              Icon(metodo.icono, color: colorPrimario),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(metodo.descripcion, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(detalle, style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario)),
                  ],
                ),
              ),
              Icon(
                seleccionado ? Icons.radio_button_checked : Icons.radio_button_off,
                color: seleccionado ? colorPrimario : colorTextoSecundario,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// PANTALLA: PAGO REALIZADO — "Resultado"
// ------------------------------------------------------------
class PantallaPagoExitoso extends StatelessWidget {
  final Pago pago;
  final Propiedad propiedad;
  const PantallaPagoExitoso({super.key, required this.pago, required this.propiedad});

  @override
  Widget build(BuildContext context) {
    final bool pendiente = pago.estado == 'pendiente';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.4, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (context, escala, child) => Transform.scale(scale: escala, child: child),
                child: Container(
                  width: 104,
                  height: 104,
                  decoration: BoxDecoration(
                    color: pendiente ? const Color(0xFFFFF3D6) : const Color(0xFFEAF7EF),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    pendiente ? Icons.schedule : Icons.check_circle,
                    size: 64,
                    color: pendiente ? const Color(0xFFE0A030) : colorPrecio,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              pendiente ? 'Pago pendiente' : '¡Pago realizado!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: colorTexto),
            ),
            const SizedBox(height: 8),
            Text(
              pendiente
                  ? 'Usa tu referencia para completar el pago. Te avisaremos cuando se acredite.'
                  : 'Le avisamos al rentador. Tu lugar en "${propiedad.titulo}" está apartado.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, color: colorTextoSecundario, height: 1.4),
            ),
            const SizedBox(height: 26),
            Tarjeta(
              color: colorFondo,
              child: Column(
                children: [
                  _FilaComprobante('Total', formatoPrecio(pago.monto), resaltar: true),
                  _FilaComprobante('Concepto', pago.concepto),
                  _FilaComprobante('Método', pago.metodo),
                  _FilaComprobante('Referencia', pago.referencia),
                  _FilaComprobante('Fecha', '${formatoFecha(pago.fecha)}, ${formatoHora(pago.fecha)}'),
                ],
              ),
            ),
            const SizedBox(height: 26),
            BotonUniRoom(
              texto: 'Escribir al rentador',
              tipo: TipoBoton.principal,
              icono: Icons.chat_bubble_outline,
              onPressed: () {
                final Conversacion c = estado.abrirConversacion(propiedad);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => PantallaChat(conversacion: c)),
                );
              },
            ),
            const SizedBox(height: 12),
            BotonUniRoom(
              texto: 'Volver al inicio',
              tipo: TipoBoton.secundario,
              onPressed: () => Navigator.of(context).popUntil((ruta) => ruta.isFirst),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilaComprobante extends StatelessWidget {
  final String etiqueta;
  final String valor;
  final bool resaltar;
  const _FilaComprobante(this.etiqueta, this.valor, {this.resaltar = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(etiqueta, style: const TextStyle(color: colorTextoSecundario)),
          ),
          Expanded(
            child: Text(
              valor,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: resaltar ? 18 : 14,
                color: resaltar ? colorPrimario : colorTexto,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
