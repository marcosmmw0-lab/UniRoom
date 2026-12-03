import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import 'busqueda.dart';
import 'inicio_sesion.dart';
import 'pago.dart';

// ------------------------------------------------------------
// PANTALLA: RENTA COMPARTIDA (propuesta 05)
//  - Con propiedad: calculadora para dividir la renta entre roomies.
//  - Sin propiedad: "Mi renta compartida" con gastos y balances.
// ------------------------------------------------------------
class PantallaRentaCompartida extends StatelessWidget {
  final Propiedad? propiedad;
  const PantallaRentaCompartida({super.key, this.propiedad});

  @override
  Widget build(BuildContext context) {
    if (propiedad != null) return _CalculadoraRoomies(propiedad: propiedad!);
    return const _MiRentaCompartida();
  }
}

// ============================================================
// CALCULADORA PARA UNA PROPIEDAD
// ============================================================
class _CalculadoraRoomies extends StatefulWidget {
  final Propiedad propiedad;
  const _CalculadoraRoomies({required this.propiedad});

  @override
  State<_CalculadoraRoomies> createState() => _CalculadoraRoomiesState();
}

class _CalculadoraRoomiesState extends State<_CalculadoraRoomies> {
  static const double _serviciosEstimados = 1200;
  late int _roomies = widget.propiedad.maxRoomies >= 2 ? 2 : 1;
  final Map<int, String> _invitados = {};

  Propiedad get p => widget.propiedad;

  Future<void> _invitar(int posicion) async {
    final TextEditingController correo = TextEditingController();
    final String? resultado = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Invitar roomie'),
        content: TextField(
          controller: correo,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(hintText: 'correo@universidad.edu.mx'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(context, correo.text.trim()),
            child: const Text('Enviar invitación'),
          ),
        ],
      ),
    );
    if (resultado != null && resultado.contains('@') && mounted) {
      setState(() => _invitados[posicion] = resultado);
      mostrarMensaje(context, 'Invitación enviada a $resultado');
    }
  }

  Future<void> _rentarEnGrupo() async {
    if (!await requiereCuenta(context, 'rentar en grupo')) return;
    if (!mounted) return;
    irA(context, PantallaPago(propiedad: p, roomies: _roomies));
  }

  @override
  Widget build(BuildContext context) {
    final double renta = p.precioMensual / _roomies;
    final double deposito = p.deposito / _roomies;
    final double servicios = _serviciosEstimados / _roomies;
    final String miNombre = estado.usuarioActual?.nombre ?? 'Tú';
    final List<Color> colores = [
      colorPrimario,
      const Color(0xFF7E63E0),
      const Color(0xFFA493EC),
      const Color(0xFFC9BDF2),
      const Color(0xFF4A32A3),
      const Color(0xFF9C8FE0),
      const Color(0xFFB3A3EC),
      const Color(0xFF6B5BA8),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Dividir renta')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(p.titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text(
            'Renta total ${formatoPrecio(p.precioMensual)} / mes · Depósito ${formatoPrecio(p.deposito)}',
            style: const TextStyle(color: colorTextoSecundario),
          ),
          const SizedBox(height: 18),
          Tarjeta(
            child: Contador(
              etiqueta: '¿Cuántos roomies serán?',
              valor: _roomies,
              minimo: 1,
              maximo: p.maxRoomies,
              onCambiar: (v) => setState(() => _roomies = v),
            ),
          ),
          const SizedBox(height: 16),
          // Resultado
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [colorPrimario, Color(0xFF7E63E0)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cada roomie paga al mes',
                    style: TextStyle(color: Color(0xE6FFFFFF), fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                  formatoPrecio(renta + servicios),
                  style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Renta ${formatoPrecio(renta)} + servicios aprox. ${formatoPrecio(servicios)}',
                  style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 13),
                ),
                const SizedBox(height: 14),
                // Barra dividida
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        for (int i = 0; i < _roomies; i++)
                          Expanded(
                            child: Container(
                              margin: EdgeInsets.only(right: i < _roomies - 1 ? 2 : 0),
                              color: i == 0 ? Colors.white : const Color(0x80FFFFFF),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Primer pago por persona: ${formatoPrecio(renta + deposito)} (renta + depósito)',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Roomies', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (int i = 0; i < _roomies; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    AvatarIniciales(
                      iniciales: i == 0 ? miNombre[0].toUpperCase() : '${i + 1}',
                      radio: 20,
                      fondo: colores[i % colores.length],
                      colorTextoAvatar: Colors.white,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            i == 0 ? '$miNombre (tú)' : (_invitados[i] ?? 'Roomie ${i + 1}'),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            i == 0
                                ? 'Organizador'
                                : (_invitados.containsKey(i) ? 'Invitación enviada' : 'Sin invitar'),
                            style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario),
                          ),
                        ],
                      ),
                    ),
                    Text(formatoPrecio(renta), style: const TextStyle(fontWeight: FontWeight.w800)),
                    if (i > 0)
                      IconButton(
                        icon: Icon(
                          _invitados.containsKey(i) ? Icons.mark_email_read_outlined : Icons.person_add_alt_1_outlined,
                          color: colorPrimario,
                        ),
                        onPressed: () => _invitar(i),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          const Text(
            'Cada roomie paga su parte desde su propia cuenta de UniRoom. '
            'El rentador recibe la renta completa cuando todos hayan pagado.',
            style: TextStyle(fontSize: 12.5, color: colorTextoSecundario, height: 1.4),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: BotonUniRoom(
            texto: _roomies > 1 ? 'Rentar en grupo · pagar mi parte' : 'Rentar solo',
            tipo: TipoBoton.principal,
            onPressed: _rentarEnGrupo,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// MI RENTA COMPARTIDA (gastos y balances)
// ============================================================
class _Saldo {
  final int usuarioId;
  double monto;
  _Saldo(this.usuarioId, this.monto);
}

class _Transferencia {
  final int deId;
  final int paraId;
  final double monto;
  const _Transferencia(this.deId, this.paraId, this.monto);
}

class _MiRentaCompartida extends StatelessWidget {
  const _MiRentaCompartida();

  /// Neto de cada roomie: lo que pagó menos lo que le tocaba.
  Map<int, double> _netos(RentaCompartida r) {
    final int n = r.participantes.length;
    final Map<int, double> neto = {for (final int id in r.participantes) id: 0};
    for (final GastoCompartido g in r.gastos) {
      if (g.esTransferencia) {
        neto[g.pagadoPorId] = (neto[g.pagadoPorId] ?? 0) + g.monto;
        neto[g.paraId!] = (neto[g.paraId!] ?? 0) - g.monto;
        continue;
      }
      final double parte = g.monto / n;
      for (final int id in r.participantes) {
        neto[id] = neto[id]! - parte;
      }
      neto[g.pagadoPorId] = (neto[g.pagadoPorId] ?? 0) + g.monto;
    }
    return neto;
  }

  /// Quién le paga a quién para quedar a mano (mínimas transferencias).
  List<_Transferencia> _saldar(Map<int, double> netos) {
    final List<_Saldo> deben = [];
    final List<_Saldo> reciben = [];
    netos.forEach((id, monto) {
      if (monto < -0.5) deben.add(_Saldo(id, -monto));
      if (monto > 0.5) reciben.add(_Saldo(id, monto));
    });
    deben.sort((a, b) => b.monto.compareTo(a.monto));
    reciben.sort((a, b) => b.monto.compareTo(a.monto));
    final List<_Transferencia> lista = [];
    int i = 0;
    int j = 0;
    while (i < deben.length && j < reciben.length) {
      final double monto = deben[i].monto < reciben[j].monto ? deben[i].monto : reciben[j].monto;
      lista.add(_Transferencia(deben[i].usuarioId, reciben[j].usuarioId, monto));
      deben[i].monto -= monto;
      reciben[j].monto -= monto;
      if (deben[i].monto < 0.5) i++;
      if (reciben[j].monto < 0.5) j++;
    }
    return lista;
  }

  Future<void> _agregarGasto(BuildContext context, RentaCompartida r) async {
    final TextEditingController concepto = TextEditingController();
    final TextEditingController monto = TextEditingController();
    int pagadoPor = estado.usuarioActual!.id;

    final bool? guardar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.of(context).viewInsets.bottom + 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Nuevo gasto', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 14),
              TextField(
                controller: concepto,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Concepto', hintText: 'Ej. Luz, internet, súper'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: monto,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Monto', prefixText: '\$ '),
              ),
              const SizedBox(height: 14),
              const Text('¿Quién lo pagó?', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final int id in r.participantes)
                    ChoiceChip(
                      label: Text(estado.usuarioPorId(id).nombre),
                      selected: pagadoPor == id,
                      showCheckmark: false,
                      selectedColor: colorClaro,
                      onSelected: (_) => setSheet(() => pagadoPor = id),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              BotonUniRoom(
                texto: 'Guardar gasto',
                tipo: TipoBoton.principal,
                onPressed: () => Navigator.pop(context, true),
              ),
            ],
          ),
        ),
      ),
    );

    final double? valor = double.tryParse(monto.text);
    if (guardar == true && concepto.text.trim().isNotEmpty && valor != null && valor > 0) {
      estado.agregarGasto(concepto: concepto.text.trim(), monto: valor, pagadoPorId: pagadoPor);
      if (context.mounted) mostrarMensaje(context, 'Gasto agregado y dividido entre ${r.participantes.length}');
    } else if (guardar == true && context.mounted) {
      mostrarMensaje(context, 'Escribe el concepto y el monto');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final RentaCompartida? r = estado.miRentaCompartida;
        if (r == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Renta compartida')),
            body: EstadoVacio(
              icono: Icons.groups_outlined,
              titulo: 'Aún no compartes renta',
              mensaje: 'Busca propiedades que aceptan roomies y divide la renta y los gastos desde la app.',
              textoBoton: 'Buscar propiedades',
              onBoton: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const PantallaBusqueda(soloCompartida: true)),
              ),
            ),
          );
        }

        final Propiedad p = estado.propiedadPorId(r.propiedadId);
        final int n = r.participantes.length;
        final int miId = estado.usuarioActual!.id;
        final Map<int, double> netos = _netos(r);
        final List<_Transferencia> transferencias = _saldar(netos);
        final double totalGastos = r.gastos
            .where((g) => !g.esTransferencia)
            .fold(0.0, (s, g) => s + g.monto);

        String nombre(int id) => id == miId ? 'Tú' : estado.usuarioPorId(id).nombre;

        return Scaffold(
          appBar: AppBar(title: const Text('Mi renta compartida')),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: colorPrimario,
            foregroundColor: Colors.white,
            onPressed: () => _agregarGasto(context, r),
            icon: const Icon(Icons.add),
            label: const Text('Agregar gasto', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
            children: [
              // Encabezado
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [colorPrimario, Color(0xFF7E63E0)]),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.titulo,
                        style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                    Text(p.ubicacion, style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 13)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _DatoBlanco(
                            titulo: 'Renta total',
                            valor: formatoPrecio(r.montoMensual),
                          ),
                        ),
                        Expanded(
                          child: _DatoBlanco(
                            titulo: 'Tu parte',
                            valor: formatoPrecio(r.montoMensual / n),
                          ),
                        ),
                        Expanded(
                          child: _DatoBlanco(
                            titulo: 'Gastos del mes',
                            valor: formatoPrecio(totalGastos),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (final int id in r.participantes)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Column(
                              children: [
                                AvatarIniciales(
                                  iniciales: estado.usuarioPorId(id).iniciales,
                                  radio: 18,
                                  fondo: Colors.white,
                                ),
                                const SizedBox(height: 4),
                                Text(nombre(id),
                                    style: const TextStyle(color: Colors.white, fontSize: 11.5)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),

              // Balance
              const TituloSeccion(
                titulo: 'Para quedar a mano',
                padding: EdgeInsets.fromLTRB(0, 22, 0, 10),
              ),
              if (transferencias.isEmpty)
                const Tarjeta(
                  child: Row(
                    children: [
                      Icon(Icons.celebration_outlined, color: colorPrecio),
                      SizedBox(width: 10),
                      Text('¡Todos están a mano!', style: TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                )
              else
                for (final _Transferencia t in transferencias)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Tarjeta(
                      color: t.deId == miId ? const Color(0xFFFFF5F5) : Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.swap_horiz,
                            color: t.deId == miId ? colorError : colorPrimario,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              t.deId == miId
                                  ? 'Le debes a ${nombre(t.paraId)}'
                                  : t.paraId == miId
                                      ? '${nombre(t.deId)} te debe'
                                      : '${nombre(t.deId)} le debe a ${nombre(t.paraId)}',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Text(
                            formatoPrecio(t.monto),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: t.deId == miId
                                  ? colorError
                                  : (t.paraId == miId ? colorPrecio : colorTexto),
                            ),
                          ),
                          if (t.deId == miId) ...[
                            const SizedBox(width: 6),
                            TextButton(
                              onPressed: () {
                                estado.saldarDeuda(deId: t.deId, paraId: t.paraId, monto: t.monto);
                                mostrarMensaje(
                                  context,
                                  'Enviaste ${formatoPrecio(t.monto)} a ${nombre(t.paraId)} por UniRoom',
                                );
                              },
                              child: const Text('Pagar'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

              // Saldos individuales
              const TituloSeccion(
                titulo: 'Saldo de cada roomie',
                padding: EdgeInsets.fromLTRB(0, 18, 0, 10),
              ),
              Tarjeta(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                child: Column(
                  children: [
                    for (final int id in r.participantes)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            AvatarIniciales(iniciales: estado.usuarioPorId(id).iniciales, radio: 16),
                            const SizedBox(width: 10),
                            Expanded(child: Text(nombre(id), style: const TextStyle(fontWeight: FontWeight.w600))),
                            Text(
                              '${netos[id]! >= 0 ? '+' : '-'}${formatoPrecio(netos[id]!.abs())}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: netos[id]! >= 0 ? colorPrecio : colorError,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              // Gastos
              TituloSeccion(
                titulo: 'Gastos compartidos',
                padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
                accion: 'Total ${formatoPrecio(totalGastos)}',
              ),
              for (final GastoCompartido g in r.gastos.reversed)
                Dismissible(
                  key: ValueKey<int>(g.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: colorError,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) => estado.eliminarGasto(g),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Tarjeta(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: colorClaro,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(g.icono, color: colorPrimario),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(g.concepto, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text(
                                  g.esTransferencia
                                      ? '${nombre(g.pagadoPorId)} → ${nombre(g.paraId!)} · ${formatoFecha(g.fecha)}'
                                      : 'Pagó ${nombre(g.pagadoPorId)} · ${formatoFecha(g.fecha)}',
                                  style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(formatoPrecio(g.monto), style: const TextStyle(fontWeight: FontWeight.w800)),
                              Text(
                                g.esTransferencia ? 'Saldado' : '${formatoPrecio(g.monto / n)} c/u',
                                style: const TextStyle(fontSize: 12, color: colorTextoSecundario),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 4),
              const Text(
                'Desliza un gasto a la izquierda para eliminarlo.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: colorTextoSecundario),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DatoBlanco extends StatelessWidget {
  final String titulo;
  final String valor;
  const _DatoBlanco({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12)),
        Text(valor, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
      ],
    );
  }
}
