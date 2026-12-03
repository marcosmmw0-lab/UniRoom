import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../datos/estado_app.dart';
import '../datos/modelos.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import 'inicio_sesion.dart';
import 'principal.dart';

// ------------------------------------------------------------
// PANTALLA: CREAR CUENTA
// ------------------------------------------------------------
class PantallaRegistro extends StatefulWidget {
  const PantallaRegistro({super.key});

  @override
  State<PantallaRegistro> createState() => _PantallaRegistroState();
}

class _PantallaRegistroState extends State<PantallaRegistro> {
  final GlobalKey<FormState> _formulario = GlobalKey<FormState>();
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _apellidos = TextEditingController();
  final TextEditingController _correo = TextEditingController();
  final TextEditingController _telefono = TextEditingController();
  final TextEditingController _contrasena = TextEditingController();
  final TextEditingController _confirmar = TextEditingController();

  TipoUsuario _tipo = TipoUsuario.estudiante;
  int? _universidadId;
  bool _verContrasena = false;
  bool _aceptaTerminos = false;
  bool _cargando = false;

  @override
  void dispose() {
    _nombre.dispose();
    _apellidos.dispose();
    _correo.dispose();
    _telefono.dispose();
    _contrasena.dispose();
    _confirmar.dispose();
    super.dispose();
  }

  Future<void> _crearCuenta() async {
    if (!_formulario.currentState!.validate()) return;
    if (_tipo == TipoUsuario.estudiante && _universidadId == null) {
      mostrarMensaje(context, 'Elige tu universidad');
      return;
    }
    if (!_aceptaTerminos) {
      mostrarMensaje(context, 'Debes aceptar los términos y el aviso de privacidad');
      return;
    }
    setState(() => _cargando = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final String? error = estado.registrar(
      nombre: _nombre.text,
      apellidos: _apellidos.text,
      correo: _correo.text,
      telefono: _telefono.text,
      contrasena: _contrasena.text,
      tipo: _tipo,
      universidadId: _tipo == TipoUsuario.estudiante ? _universidadId : null,
    );
    if (!mounted) return;
    setState(() => _cargando = false);
    if (error != null) {
      mostrarMensaje(context, error);
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PantallaPrincipal()),
      (ruta) => false,
    );
    mostrarMensaje(context, '¡Bienvenido a UniRoom, ${_nombre.text.trim()}! 🎉');
  }

  Future<void> _elegirUniversidad() async {
    final int? id = await elegirUniversidad(context, _universidadId);
    if (id != null) setState(() => _universidadId = id);
  }

  @override
  Widget build(BuildContext context) {
    final Universidad? universidad =
        _universidadId == null ? null : estado.universidadPorId(_universidadId!);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Form(
              key: _formulario,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                children: [
                  const Text(
                    'Crea tu cuenta',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: colorTexto,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Encuentra vivienda segura cerca de tu universidad.',
                    style: TextStyle(fontSize: 15, color: colorTextoSecundario),
                  ),
                  const SizedBox(height: 22),
                  const _Etiqueta('¿Cómo usarás UniRoom?'),
                  Row(
                    children: [
                      Expanded(
                        child: _OpcionTipo(
                          icono: Icons.school_outlined,
                          titulo: 'Estudiante',
                          descripcion: 'Busco dónde vivir',
                          seleccionado: _tipo == TipoUsuario.estudiante,
                          onTap: () => setState(() => _tipo = TipoUsuario.estudiante),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _OpcionTipo(
                          icono: Icons.key_outlined,
                          titulo: 'Rentador',
                          descripcion: 'Quiero rentar',
                          seleccionado: _tipo == TipoUsuario.rentador,
                          onTap: () => setState(() => _tipo = TipoUsuario.rentador),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const _Etiqueta('Nombre'),
                  TextFormField(
                    controller: _nombre,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Ej. Ana',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().length < 2) ? 'Escribe tu nombre' : null,
                  ),
                  const SizedBox(height: 14),
                  const _Etiqueta('Apellidos'),
                  TextFormField(
                    controller: _apellidos,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Ej. García Torres',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Escribe tus apellidos' : null,
                  ),
                  const SizedBox(height: 14),
                  const _Etiqueta('Correo electrónico'),
                  TextFormField(
                    controller: _correo,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: _tipo == TipoUsuario.estudiante
                          ? 'tu.correo@universidad.edu.mx'
                          : 'tu.correo@gmail.com',
                      prefixIcon: const Icon(Icons.mail_outline),
                    ),
                    validator: (v) {
                      final String valor = (v ?? '').trim();
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(valor)) {
                        return 'Escribe un correo válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  const _Etiqueta('Teléfono'),
                  TextFormField(
                    controller: _telefono,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    decoration: const InputDecoration(
                      hintText: '10 dígitos',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.length != 10) ? 'El teléfono debe tener 10 dígitos' : null,
                  ),
                  if (_tipo == TipoUsuario.estudiante) ...[
                    const SizedBox(height: 14),
                    const _Etiqueta('Universidad'),
                    Material(
                      color: colorFondo,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _elegirUniversidad,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          child: Row(
                            children: [
                              const Icon(Icons.school_outlined, color: colorTextoSecundario),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  universidad == null
                                      ? 'Selecciona tu universidad'
                                      : '${universidad.siglas} · ${universidad.campus}',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: universidad == null ? colorTextoSecundario : colorTexto,
                                  ),
                                ),
                              ),
                              const Icon(Icons.expand_more, color: colorTextoSecundario),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  const _Etiqueta('Contraseña'),
                  TextFormField(
                    controller: _contrasena,
                    obscureText: !_verContrasena,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: 'Mínimo 6 caracteres',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_verContrasena ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _verContrasena = !_verContrasena),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.length < 6) ? 'Usa al menos 6 caracteres' : null,
                  ),
                  const SizedBox(height: 14),
                  const _Etiqueta('Confirmar contraseña'),
                  TextFormField(
                    controller: _confirmar,
                    obscureText: !_verContrasena,
                    decoration: const InputDecoration(
                      hintText: 'Repite tu contraseña',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (v) =>
                        v != _contrasena.text ? 'Las contraseñas no coinciden' : null,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Checkbox(
                        value: _aceptaTerminos,
                        onChanged: (v) => setState(() => _aceptaTerminos = v ?? false),
                      ),
                      const Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: 'Acepto los ',
                            style: TextStyle(color: colorTextoSecundario),
                            children: [
                              TextSpan(
                                text: 'Términos de uso',
                                style: TextStyle(color: colorPrimario, fontWeight: FontWeight.w700),
                              ),
                              TextSpan(text: ' y el '),
                              TextSpan(
                                text: 'Aviso de privacidad',
                                style: TextStyle(color: colorPrimario, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  BotonUniRoom(
                    texto: 'Crear cuenta',
                    tipo: TipoBoton.principal,
                    cargando: _cargando,
                    onPressed: _crearCuenta,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('¿Ya tienes cuenta?', style: TextStyle(color: colorTextoSecundario)),
                      TextButton(
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const PantallaInicioSesion()),
                        ),
                        child: const Text('Inicia sesión', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  final String texto;
  const _Etiqueta(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 2),
      child: Text(
        texto,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: colorTexto),
      ),
    );
  }
}

class _OpcionTipo extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String descripcion;
  final bool seleccionado;
  final VoidCallback onTap;

  const _OpcionTipo({
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.seleccionado,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: seleccionado ? colorClaro : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: seleccionado ? colorPrimario : colorBorde,
            width: seleccionado ? 2 : 1.2,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icono, color: seleccionado ? colorPrimario : colorTextoSecundario),
            const SizedBox(height: 8),
            Text(
              titulo,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 15,
                color: seleccionado ? colorPrimario : colorTexto,
              ),
            ),
            Text(descripcion, style: const TextStyle(fontSize: 12.5, color: colorTextoSecundario)),
          ],
        ),
      ),
    );
  }
}
