import 'package:flutter/material.dart';

import '../datos/estado_app.dart';
import '../tema.dart';
import '../utilidades.dart';
import '../widgets/comunes.dart';
import 'principal.dart';
import 'registro.dart';

// ------------------------------------------------------------
// PANTALLA: INICIAR SESIÓN
// Usuario de prueba: ana.garcia@uanl.edu.mx / 123456
// ------------------------------------------------------------
class PantallaInicioSesion extends StatefulWidget {
  /// true = al terminar regresa a la pantalla anterior
  /// (cuando el invitado intenta contactar, pagar o publicar).
  final bool volverAlTerminar;

  const PantallaInicioSesion({super.key, this.volverAlTerminar = false});

  @override
  State<PantallaInicioSesion> createState() => _PantallaInicioSesionState();
}

class _PantallaInicioSesionState extends State<PantallaInicioSesion> {
  final GlobalKey<FormState> _formulario = GlobalKey<FormState>();
  final TextEditingController _correo = TextEditingController();
  final TextEditingController _contrasena = TextEditingController();
  bool _verContrasena = false;
  bool _cargando = false;

  @override
  void dispose() {
    _correo.dispose();
    _contrasena.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _cargando = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final String? error = estado.iniciarSesion(_correo.text, _contrasena.text);
    if (!mounted) return;
    setState(() => _cargando = false);
    if (error != null) {
      mostrarMensaje(context, error);
      return;
    }
    final String nombre = estado.usuarioActual!.nombre;
    if (widget.volverAlTerminar) {
      Navigator.of(context).pop(true);
    } else {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PantallaPrincipal()),
        (ruta) => false,
      );
    }
    mostrarMensaje(context, '¡Hola de nuevo, $nombre! 👋');
  }

  void _usarCuentaDemo() {
    setState(() {
      _correo.text = 'ana.garcia@uanl.edu.mx';
      _contrasena.text = '123456';
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  const Center(child: LogoUniRoom(tamano: 72)),
                  const SizedBox(height: 20),
                  const Text(
                    'Bienvenido de nuevo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: colorTexto,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Inicia sesión para continuar tu búsqueda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: colorTextoSecundario),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    controller: _correo,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: (v) =>
                        (v == null || !v.contains('@')) ? 'Escribe tu correo' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _contrasena,
                    obscureText: !_verContrasena,
                    onFieldSubmitted: (_) => _entrar(),
                    decoration: InputDecoration(
                      hintText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(_verContrasena ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                        onPressed: () => setState(() => _verContrasena = !_verContrasena),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Escribe tu contraseña' : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => mostrarMensaje(
                        context,
                        'Te enviaremos un enlace para recuperar tu contraseña',
                      ),
                      child: const Text('¿Olvidaste tu contraseña?'),
                    ),
                  ),
                  const SizedBox(height: 6),
                  BotonUniRoom(
                    texto: 'Iniciar sesión',
                    tipo: TipoBoton.principal,
                    cargando: _cargando,
                    onPressed: _entrar,
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text('o', style: TextStyle(color: colorTextoSecundario)),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 18),
                  BotonUniRoom(
                    texto: 'Continuar con Google',
                    tipo: TipoBoton.secundario,
                    icono: Icons.g_mobiledata,
                    onPressed: () => mostrarMensaje(
                      context,
                      'El acceso con Google se activará al conectar el servidor',
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Cuenta de prueba para la presentación
                  Tarjeta(
                    color: colorFondo,
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline, color: colorPrimario),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'Cuenta de prueba:\nana.garcia@uanl.edu.mx · 123456',
                            style: TextStyle(fontSize: 13, color: colorTextoSecundario, height: 1.35),
                          ),
                        ),
                        TextButton(onPressed: _usarCuentaDemo, child: const Text('Usar')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('¿No tienes cuenta?', style: TextStyle(color: colorTextoSecundario)),
                      TextButton(
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(builder: (_) => const PantallaRegistro()),
                        ),
                        child: const Text('Regístrate', style: TextStyle(fontWeight: FontWeight.w700)),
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

// ------------------------------------------------------------
// Pide iniciar sesión cuando un invitado quiere contactar,
// pagar o publicar. Regresa true si ya hay sesión.
// ------------------------------------------------------------
Future<bool> requiereCuenta(BuildContext context, String accion) async {
  if (!estado.esInvitado) return true;
  final bool? ir = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.lock_outline, color: colorPrimario),
      title: const Text('Necesitas una cuenta'),
      content: Text('Para $accion inicia sesión o crea tu cuenta gratis.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Ahora no'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Iniciar sesión'),
        ),
      ],
    ),
  );
  if (ir == true && context.mounted) {
    await irA<bool>(context, const PantallaInicioSesion(volverAlTerminar: true));
  }
  return !estado.esInvitado;
}
