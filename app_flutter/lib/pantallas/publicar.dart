import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import 'detalle_propiedad.dart';

// ------------------------------------------------------------
// PANTALLA: PUBLICAR PROPIEDAD (botón + de la barra inferior)
// ------------------------------------------------------------
class PantallaPublicar extends StatefulWidget {
  const PantallaPublicar({super.key});

  @override
  State<PantallaPublicar> createState() => _PantallaPublicarState();
}

class _PantallaPublicarState extends State<PantallaPublicar> {
  final GlobalKey<FormState> _formulario = GlobalKey<FormState>();
  final TextEditingController _titulo = TextEditingController();
  final TextEditingController _precio = TextEditingController();
  final TextEditingController _deposito = TextEditingController();
  final TextEditingController _direccion = TextEditingController();
  final TextEditingController _colonia = TextEditingController();
  final TextEditingController _ciudad = TextEditingController();
  final TextEditingController _entidad = TextEditingController();
  final TextEditingController _metros = TextEditingController();
  final TextEditingController _descripcion = TextEditingController();

  Categoria _categoria = Categoria.departamento;
  int _habitaciones = 1;
  int _banos = 1;
  bool _amueblado = true;
  bool _compartida = false;
  int _maxRoomies = 2;
  final Set<String> _servicios = {'Wi-Fi', 'Agua'};
  final List<Espacio> _espacios = [Espacio.fachada, Espacio.sala, Espacio.recamara, Espacio.cocina, Espacio.bano];
  bool _publicando = false;

  @override
  void initState() {
    super.initState();
    _ciudad.text = estado.universidadActual.ciudad;
  }

  @override
  void dispose() {
    for (final TextEditingController c in [
      _titulo, _precio, _deposito, _direccion, _colonia,
      _ciudad, _entidad, _metros, _descripcion,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _requerido(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  String? _numero(String? v) {
    final double? n = double.tryParse(v ?? '');
    if (n == null || n <= 0) return 'Escribe una cantidad';
    return null;
  }

  Future<void> _publicar() async {
    if (!_formulario.currentState!.validate()) {
      mostrarMensaje(context, 'Revisa los campos marcados en rojo');
      return;
    }
    setState(() => _publicando = true);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;
    final Propiedad nueva = estado.publicarPropiedad(
      categoria: _categoria,
      titulo: _titulo.text.trim(),
      descripcion: _descripcion.text.trim(),
      direccion: _direccion.text.trim(),
      colonia: _colonia.text.trim(),
      ciudad: _ciudad.text.trim(),
      entidad: _entidad.text.trim(),
      precioMensual: double.parse(_precio.text),
      deposito: double.tryParse(_deposito.text) ?? 0,
      habitaciones: _habitaciones,
      banos: _banos,
      metros2: int.tryParse(_metros.text) ?? 0,
      amueblado: _amueblado,
      aceptaCompartida: _compartida,
      maxRoomies: _maxRoomies,
      servicios: _servicios.toList(),
      espacios: List<Espacio>.from(_espacios),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => PantallaDetallePropiedad(propiedad: nueva)),
    );
    mostrarMensaje(context, '¡Tu propiedad ya está publicada! 🎉');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publicar propiedad')),
      body: Form(
        key: _formulario,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            // Fotos
            InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => mostrarMensaje(
                context,
                'La carga de fotos se activará al conectar la base de datos',
              ),
              child: Container(
                height: 130,
                decoration: BoxDecoration(
                  color: colorFondo,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colorClaro, width: 2),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, color: colorPrimario, size: 34),
                    SizedBox(height: 8),
                    Text('Agregar fotos', style: TextStyle(fontWeight: FontWeight.w800, color: colorPrimario)),
                    Text('Hasta 10 fotos · JPG o PNG',
                        style: TextStyle(fontSize: 12, color: colorTextoSecundario)),
                  ],
                ),
              ),
            ),

            const _Seccion('Tipo de propiedad'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final Categoria c in Categoria.values)
                  ChoiceChip(
                    avatar: Icon(c.icono, size: 18,
                        color: _categoria == c ? colorPrimario : colorTextoSecundario),
                    label: Text(c.singular),
                    selected: _categoria == c,
                    showCheckmark: false,
                    selectedColor: colorClaro,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _categoria == c ? colorPrimario : colorTexto,
                    ),
                    onSelected: (_) => setState(() => _categoria = c),
                  ),
              ],
            ),

            const _Seccion('Información general'),
            TextFormField(
              controller: _titulo,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Título del anuncio', hintText: 'Ej. Depa cerca de la UANL'),
              validator: _requerido,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _precio,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: _categoria == Categoria.roomie ? 'Renta por persona' : 'Renta mensual',
                      prefixText: '\$ ',
                    ),
                    validator: _numero,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _deposito,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(labelText: 'Depósito', prefixText: '\$ '),
                  ),
                ),
              ],
            ),

            const _Seccion('Ubicación'),
            TextFormField(
              controller: _direccion,
              decoration: const InputDecoration(labelText: 'Calle y número'),
              validator: _requerido,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _colonia,
              decoration: const InputDecoration(labelText: 'Colonia'),
              validator: _requerido,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _ciudad,
                    decoration: const InputDecoration(labelText: 'Ciudad / municipio'),
                    validator: _requerido,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _entidad,
                    decoration: const InputDecoration(labelText: 'Estado'),
                    validator: _requerido,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Se mostrará la distancia a ${estado.universidadActual.siglas} y otras universidades cercanas.',
              style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario),
            ),

            const _Seccion('Características'),
            Contador(
              etiqueta: 'Recámaras',
              valor: _habitaciones,
              onCambiar: (v) => setState(() => _habitaciones = v),
            ),
            const SizedBox(height: 10),
            Contador(
              etiqueta: 'Baños',
              valor: _banos,
              maximo: 6,
              onCambiar: (v) => setState(() => _banos = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _metros,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: 'Superficie', suffixText: 'm²'),
              validator: _numero,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Amueblado', style: TextStyle(fontWeight: FontWeight.w600)),
              value: _amueblado,
              onChanged: (v) => setState(() => _amueblado = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Acepta renta compartida', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('Los roomies podrán dividir la renta en la app'),
              value: _compartida,
              onChanged: (v) => setState(() => _compartida = v),
            ),
            if (_compartida)
              Contador(
                etiqueta: 'Máximo de roomies',
                valor: _maxRoomies,
                minimo: 2,
                maximo: 8,
                onCambiar: (v) => setState(() => _maxRoomies = v),
              ),

            const _Seccion('Servicios incluidos'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final String s in serviciosDisponibles)
                  FilterChip(
                    avatar: Icon(iconoServicio(s), size: 17,
                        color: _servicios.contains(s) ? colorPrimario : colorTextoSecundario),
                    label: Text(s),
                    selected: _servicios.contains(s),
                    showCheckmark: false,
                    selectedColor: colorClaro,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _servicios.add(s);
                      } else {
                        _servicios.remove(s);
                      }
                    }),
                  ),
              ],
            ),

            const _Seccion('Espacios del recorrido virtual'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final Espacio e in Espacio.values)
                  FilterChip(
                    avatar: Icon(e.icono, size: 17,
                        color: _espacios.contains(e) ? colorPrimario : colorTextoSecundario),
                    label: Text(e.nombre),
                    selected: _espacios.contains(e),
                    showCheckmark: false,
                    selectedColor: colorClaro,
                    onSelected: (v) => setState(() {
                      if (v) {
                        _espacios.add(e);
                      } else {
                        _espacios.remove(e);
                      }
                    }),
                  ),
              ],
            ),

            const _Seccion('Descripción'),
            TextFormField(
              controller: _descripcion,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Cuenta cómo es el lugar, qué hay cerca, reglas de la casa...',
              ),
              validator: (v) =>
                  (v == null || v.trim().length < 20) ? 'Escribe al menos 20 caracteres' : null,
            ),
            const SizedBox(height: 24),
            BotonUniRoom(
              texto: 'Publicar propiedad',
              tipo: TipoBoton.principal,
              cargando: _publicando,
              onPressed: _publicar,
            ),
          ],
        ),
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  final String texto;
  const _Seccion(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800, color: colorTexto),
      ),
    );
  }
}
