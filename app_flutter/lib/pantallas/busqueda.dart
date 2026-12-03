import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';

// ------------------------------------------------------------
// PANTALLA: BÚSQUEDA POR DISTANCIA A LA UNIVERSIDAD (propuesta 01)
// ------------------------------------------------------------
class PantallaBusqueda extends StatefulWidget {
  final Categoria? categoriaInicial;
  final bool enfocarTexto;
  final bool abrirFiltros;
  final bool soloCompartida;

  const PantallaBusqueda({
    super.key,
    this.categoriaInicial,
    this.enfocarTexto = false,
    this.abrirFiltros = false,
    this.soloCompartida = false,
  });

  @override
  State<PantallaBusqueda> createState() => _PantallaBusquedaState();
}

class _PantallaBusquedaState extends State<PantallaBusqueda> {
  static const double _sinLimiteKm = 30;
  static const double _precioTope = 15000;

  final TextEditingController _texto = TextEditingController();
  Categoria? _categoria;
  double _distanciaMax = _sinLimiteKm;
  double _precioMax = _precioTope;
  bool _soloAmuebladas = false;
  bool _soloCompartida = false;
  String _orden = 'distancia';

  @override
  void initState() {
    super.initState();
    _categoria = widget.categoriaInicial;
    _soloCompartida = widget.soloCompartida;
    if (widget.abrirFiltros) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _abrirFiltros());
    }
  }

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  int get _filtrosActivos {
    int n = 0;
    if (_distanciaMax < _sinLimiteKm) n++;
    if (_precioMax < _precioTope) n++;
    if (_soloAmuebladas) n++;
    if (_soloCompartida) n++;
    return n;
  }

  Future<void> _abrirFiltros() async {
    double distancia = _distanciaMax;
    double precio = _precioMax;
    bool amuebladas = _soloAmuebladas;
    bool compartida = _soloCompartida;

    final bool? aplicar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Filtros',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: colorTexto),
                    ),
                    const SizedBox(height: 16),
                    // Universidad de referencia
                    ListenableBuilder(
                      listenable: estado,
                      builder: (context, _) => Tarjeta(
                        color: colorFondo,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            const Icon(Icons.school_outlined, color: colorPrimario),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Distancia medida desde',
                                      style: TextStyle(fontSize: 12, color: colorTextoSecundario)),
                                  Text(
                                    '${estado.universidadActual.siglas} · ${estado.universidadActual.campus}',
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => mostrarSelectorUniversidad(context),
                              child: const Text('Cambiar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _TituloFiltro(
                      titulo: 'Distancia máxima',
                      valor: distancia >= _sinLimiteKm
                          ? 'Sin límite'
                          : 'Hasta ${distancia.toStringAsFixed(distancia < 10 ? 1 : 0)} km',
                    ),
                    Slider(
                      value: distancia,
                      min: 0.5,
                      max: _sinLimiteKm,
                      divisions: 59,
                      onChanged: (v) => setSheet(() => distancia = v),
                    ),
                    _TituloFiltro(
                      titulo: 'Precio máximo',
                      valor: precio >= _precioTope ? 'Cualquiera' : formatoPrecio(precio),
                    ),
                    Slider(
                      value: precio,
                      min: 1000,
                      max: _precioTope,
                      divisions: 28,
                      onChanged: (v) => setSheet(() => precio = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Solo amuebladas', style: TextStyle(fontWeight: FontWeight.w600)),
                      value: amuebladas,
                      onChanged: (v) => setSheet(() => amuebladas = v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Aceptan renta compartida', style: TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: const Text('Para dividir gastos entre roomies'),
                      value: compartida,
                      onChanged: (v) => setSheet(() => compartida = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setSheet(() {
                              distancia = _sinLimiteKm;
                              precio = _precioTope;
                              amuebladas = false;
                              compartida = false;
                            }),
                            child: const Text('Limpiar'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Aplicar'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (aplicar == true && mounted) {
      setState(() {
        _distanciaMax = distancia;
        _precioMax = precio;
        _soloAmuebladas = amuebladas;
        _soloCompartida = compartida;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: estado,
      builder: (context, _) {
        final List<Propiedad> resultados = estado.buscar(
          texto: _texto.text,
          categoria: _categoria,
          distanciaMaxKm: _distanciaMax >= _sinLimiteKm ? double.infinity : _distanciaMax,
          precioMax: _precioMax >= _precioTope ? double.infinity : _precioMax,
          soloAmuebladas: _soloAmuebladas,
          soloCompartida: _soloCompartida,
          orden: _orden,
        );

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: TextField(
              controller: _texto,
              autofocus: widget.enfocarTexto,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Buscar por zona o universidad...',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _texto.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _texto.clear()),
                      ),
              ),
            ),
            actions: [
              IconButton(
                onPressed: _abrirFiltros,
                icon: Badge(
                  isLabelVisible: _filtrosActivos > 0,
                  label: Text('$_filtrosActivos'),
                  child: const Icon(Icons.tune, color: colorPrimario),
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
          body: Column(
            children: [
              // Categorías
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  children: [
                    _Chip(
                      texto: 'Todos',
                      seleccionado: _categoria == null,
                      onTap: () => setState(() => _categoria = null),
                    ),
                    for (final Categoria c in Categoria.values)
                      _Chip(
                        texto: c.plural,
                        icono: c.icono,
                        seleccionado: _categoria == c,
                        onTap: () => setState(() => _categoria = c),
                      ),
                  ],
                ),
              ),
              // Resumen y orden
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${resultados.length} ${resultados.length == 1 ? 'resultado' : 'resultados'} · '
                        'cerca de ${estado.universidadActual.siglas}',
                        style: const TextStyle(color: colorTextoSecundario, fontWeight: FontWeight.w600),
                      ),
                    ),
                    PopupMenuButton<String>(
                      initialValue: _orden,
                      onSelected: (v) => setState(() => _orden = v),
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'distancia', child: Text('Más cercanas')),
                        PopupMenuItem(value: 'precio', child: Text('Menor precio')),
                        PopupMenuItem(value: 'calificacion', child: Text('Mejor calificadas')),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.swap_vert, size: 18, color: colorPrimario),
                            const SizedBox(width: 4),
                            Text(
                              switch (_orden) {
                                'precio' => 'Precio',
                                'calificacion' => 'Calificación',
                                _ => 'Distancia',
                              },
                              style: const TextStyle(color: colorPrimario, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: resultados.isEmpty
                    ? EstadoVacio(
                        icono: Icons.search_off,
                        titulo: 'Sin resultados',
                        mensaje: 'Prueba con otra zona, aumenta la distancia o quita algunos filtros.',
                        textoBoton: 'Quitar filtros',
                        onBoton: () => setState(() {
                          _texto.clear();
                          _categoria = null;
                          _distanciaMax = _sinLimiteKm;
                          _precioMax = _precioTope;
                          _soloAmuebladas = false;
                          _soloCompartida = false;
                        }),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: resultados.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) =>
                            TarjetaPropiedadCompacta(propiedad: resultados[i]),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TituloFiltro extends StatelessWidget {
  final String titulo;
  final String valor;
  const _TituloFiltro({required this.titulo, required this.valor});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
        ),
        Text(valor, style: const TextStyle(color: colorPrimario, fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String texto;
  final IconData? icono;
  final bool seleccionado;
  final VoidCallback onTap;

  const _Chip({
    required this.texto,
    required this.seleccionado,
    required this.onTap,
    this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: seleccionado ? colorPrimario : colorFondo,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icono != null) ...[
                  Icon(icono, size: 16, color: seleccionado ? Colors.white : colorPrimario),
                  const SizedBox(width: 6),
                ],
                Text(
                  texto,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: seleccionado ? Colors.white : colorTexto,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
