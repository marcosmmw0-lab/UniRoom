import 'package:flutter/foundation.dart';

import '../utilidades.dart';
import 'datos_ejemplo.dart';
import 'modelos.dart';

// ------------------------------------------------------------
// ESTADO DE LA APLICACIÓN
//
// Por ahora todo vive en memoria con los datos de ejemplo.
// Cada método indica la consulta SQL que lo reemplazará cuando
// conectemos la base de datos (ver base_de_datos/04_consultas_app.sql).
// Las pantallas NO cambian al conectar: solo este archivo.
// ------------------------------------------------------------
class EstadoApp extends ChangeNotifier {
  final List<Universidad> universidades = List.of(universidadesEjemplo());
  final List<Usuario> usuarios = List.of(usuariosEjemplo());
  final List<Propiedad> propiedades = propiedadesEjemplo();
  final List<Conversacion> conversaciones = conversacionesEjemplo();
  final List<MetodoPago> metodosPago = List.of(metodosPagoEjemplo());
  final List<Pago> pagos = pagosEjemplo();
  final RentaCompartida _rentaCompartida = rentaCompartidaEjemplo();

  Usuario? usuarioActual;
  int universidadSeleccionadaId = 1;
  int _siguienteId = 1000;

  // Contraseñas de prueba (en la BD se guardan con hash).
  // Todos los usuarios de ejemplo usan: 123456
  final Map<String, String> _contrasenas = {};

  // Tabla: favoritos (usuario_id, propiedad_id)
  final Map<int, Set<int>> _favoritosPorUsuario = {
    1: {1, 3},
  };
  final Set<int> _favoritosInvitado = {};

  int _nuevoId() => _siguienteId++;

  // ----------------------------------------------------------
  // SESIÓN  (Q01 / Q02 en 04_consultas_app.sql)
  // ----------------------------------------------------------
  bool get esInvitado => usuarioActual == null;

  Usuario? _usuarioPorCorreo(String correo) {
    final String buscado = correo.trim().toLowerCase();
    for (final Usuario u in usuarios) {
      if (u.correo.toLowerCase() == buscado) return u;
    }
    return null;
  }

  /// Regresa null si todo salió bien, o el mensaje de error.
  String? iniciarSesion(String correo, String contrasena) {
    final Usuario? usuario = _usuarioPorCorreo(correo);
    if (usuario == null) return 'No encontramos una cuenta con ese correo';
    final String esperada =
        _contrasenas[usuario.correo.toLowerCase()] ?? '123456';
    if (contrasena != esperada) return 'La contraseña es incorrecta';
    usuarioActual = usuario;
    if (usuario.universidadId != null) {
      universidadSeleccionadaId = usuario.universidadId!;
    }
    notifyListeners();
    return null;
  }

  String? registrar({
    required String nombre,
    required String apellidos,
    required String correo,
    required String telefono,
    required String contrasena,
    required TipoUsuario tipo,
    int? universidadId,
  }) {
    if (_usuarioPorCorreo(correo) != null) {
      return 'Ya existe una cuenta con ese correo';
    }
    final Usuario nuevo = Usuario(
      id: _nuevoId(),
      nombre: nombre.trim(),
      apellidos: apellidos.trim(),
      correo: correo.trim().toLowerCase(),
      telefono: telefono.trim(),
      tipo: tipo,
      universidadId: universidadId,
    );
    usuarios.add(nuevo);
    _contrasenas[nuevo.correo] = contrasena;
    usuarioActual = nuevo;
    if (universidadId != null) universidadSeleccionadaId = universidadId;
    notifyListeners();
    return null;
  }

  void entrarComoInvitado() {
    usuarioActual = null;
    notifyListeners();
  }

  void cerrarSesion() {
    usuarioActual = null;
    notifyListeners();
  }

  // ----------------------------------------------------------
  // CONSULTAS BÁSICAS
  // ----------------------------------------------------------
  Universidad universidadPorId(int id) =>
      universidades.firstWhere((u) => u.id == id);

  Usuario usuarioPorId(int id) => usuarios.firstWhere((u) => u.id == id);

  Propiedad propiedadPorId(int id) =>
      propiedades.firstWhere((p) => p.id == id);

  Universidad get universidadActual =>
      universidadPorId(universidadSeleccionadaId);

  void cambiarUniversidad(int id) {
    universidadSeleccionadaId = id;
    notifyListeners();
  }

  // ----------------------------------------------------------
  // BÚSQUEDA POR DISTANCIA  (Q03 / Q04 / vista v_propiedades_distancia)
  // ----------------------------------------------------------
  double distanciaA(Propiedad p, [Universidad? universidad]) {
    final Universidad u = universidad ?? universidadActual;
    return distanciaKm(p.latitud, p.longitud, u.latitud, u.longitud);
  }

  /// Universidades a menos de 25 km de la propiedad, de la más cercana a la más lejana.
  List<Universidad> universidadesCercanas(Propiedad p) {
    final List<Universidad> lista =
        universidades.where((u) => distanciaA(p, u) <= 25).toList();
    lista.sort((a, b) => distanciaA(p, a).compareTo(distanciaA(p, b)));
    return lista;
  }

  List<Propiedad> get _disponibles =>
      propiedades.where((p) => p.disponible).toList();

  /// Las más cercanas a la universidad elegida (y mejor calificadas).
  List<Propiedad> recomendadas() {
    final List<Propiedad> lista = _disponibles;
    lista.sort((a, b) {
      final int porDistancia = distanciaA(a).compareTo(distanciaA(b));
      if (porDistancia != 0) return porDistancia;
      return b.calificacion.compareTo(a.calificacion);
    });
    return lista.take(5).toList();
  }

  List<Propiedad> publicacionesNuevas() {
    final List<Propiedad> lista = _disponibles;
    lista.sort((a, b) => b.fechaPublicacion.compareTo(a.fechaPublicacion));
    return lista.take(6).toList();
  }

  List<Propiedad> buscar({
    String texto = '',
    Categoria? categoria,
    double distanciaMaxKm = double.infinity,
    double precioMax = double.infinity,
    bool soloAmuebladas = false,
    bool soloCompartida = false,
    String orden = 'distancia',
  }) {
    final String buscado = normalizar(texto);
    final List<Propiedad> lista = _disponibles.where((p) {
      if (categoria != null && p.categoria != categoria) return false;
      if (p.precioMensual > precioMax) return false;
      if (soloAmuebladas && !p.amueblado) return false;
      if (soloCompartida && !p.aceptaCompartida) return false;
      if (distanciaA(p) > distanciaMaxKm) return false;
      if (buscado.isNotEmpty) {
        final String unis = universidadesCercanas(p)
            .map((u) => '${u.siglas} ${u.nombre} ${u.campus}')
            .join(' ');
        final String campo = normalizar(
          '${p.titulo} ${p.colonia} ${p.ciudad} ${p.entidad} '
          '${p.categoria.singular} $unis',
        );
        if (!campo.contains(buscado)) return false;
      }
      return true;
    }).toList();

    switch (orden) {
      case 'precio':
        lista.sort((a, b) => a.precioMensual.compareTo(b.precioMensual));
      case 'calificacion':
        lista.sort((a, b) => b.calificacion.compareTo(a.calificacion));
      default:
        lista.sort((a, b) => distanciaA(a).compareTo(distanciaA(b)));
    }
    return lista;
  }

  // ----------------------------------------------------------
  // FAVORITOS / GUARDADOS  (Q05 / Q06)
  // ----------------------------------------------------------
  Set<int> get _favoritos {
    final Usuario? u = usuarioActual;
    if (u == null) return _favoritosInvitado;
    return _favoritosPorUsuario.putIfAbsent(u.id, () => <int>{});
  }

  bool esFavorito(int propiedadId) => _favoritos.contains(propiedadId);

  void alternarFavorito(int propiedadId) {
    final Set<int> favoritos = _favoritos;
    if (!favoritos.remove(propiedadId)) favoritos.add(propiedadId);
    notifyListeners();
  }

  List<Propiedad> get propiedadesGuardadas =>
      propiedades.where((p) => _favoritos.contains(p.id)).toList();

  // ----------------------------------------------------------
  // CHAT  (Q07 / Q08 / Q09)
  // ----------------------------------------------------------
  List<Conversacion> get misConversaciones {
    final Usuario? u = usuarioActual;
    if (u == null) return [];
    final List<Conversacion> lista = conversaciones
        .where((c) => c.estudianteId == u.id || c.rentadorId == u.id)
        .where((c) => c.mensajes.isNotEmpty)
        .toList();
    lista.sort((a, b) => b.ultimo!.fecha.compareTo(a.ultimo!.fecha));
    return lista;
  }

  Usuario otroParticipante(Conversacion c) {
    final int miId = usuarioActual?.id ?? -1;
    return usuarioPorId(c.estudianteId == miId ? c.rentadorId : c.estudianteId);
  }

  int noLeidos(Conversacion c) {
    final int miId = usuarioActual?.id ?? -1;
    return c.mensajes.where((m) => !m.leido && m.remitenteId != miId).length;
  }

  int get totalNoLeidos =>
      misConversaciones.fold(0, (suma, c) => suma + noLeidos(c));

  void marcarLeidos(Conversacion c) {
    if (noLeidos(c) == 0) return;
    for (final Mensaje m in c.mensajes) {
      m.leido = true;
    }
    notifyListeners();
  }

  /// Busca la conversación del usuario sobre esa propiedad o crea una nueva.
  Conversacion abrirConversacion(Propiedad p) {
    final int miId = usuarioActual!.id;
    for (final Conversacion c in conversaciones) {
      if (c.propiedadId == p.id && c.estudianteId == miId) return c;
    }
    final Conversacion nueva = Conversacion(
      id: _nuevoId(),
      propiedadId: p.id,
      estudianteId: miId,
      rentadorId: p.rentadorId,
      mensajes: [],
    );
    conversaciones.add(nueva);
    return nueva;
  }

  void enviarMensaje(Conversacion c, String texto) {
    final Usuario? u = usuarioActual;
    final String limpio = texto.trim();
    if (u == null || limpio.isEmpty) return;

    c.mensajes.add(Mensaje(
      id: _nuevoId(),
      remitenteId: u.id,
      contenido: limpio,
      fecha: DateTime.now(),
    ));
    notifyListeners();

    // Simulación: el rentador responde (se quitará al conectar la BD).
    final int otroId = u.id == c.rentadorId ? c.estudianteId : c.rentadorId;
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      c.mensajes.add(Mensaje(
        id: _nuevoId(),
        remitenteId: otroId,
        contenido: _respuestaAutomatica(limpio, c),
        fecha: DateTime.now(),
        leido: false,
      ));
      notifyListeners();
    });
  }

  String _respuestaAutomatica(String texto, Conversacion c) {
    final String t = normalizar(texto);
    final Propiedad p = propiedadPorId(c.propiedadId);
    if (t.contains('visita')) {
      return '¡Perfecto! Te confirmo la visita. Te comparto la ubicación exacta por aquí 📍';
    }
    if (t.contains('disponible')) {
      return '¡Sí, sigue disponible! ¿Te gustaría agendar una visita?';
    }
    if (t.contains('precio') || t.contains('cuanto') || t.contains('costo')) {
      return 'La renta es de ${formatoPrecio(p.precioMensual)} al mes y el depósito de ${formatoPrecio(p.deposito)}.';
    }
    if (t.contains('pago') || t.contains('pague')) {
      return '¡Recibido! Ya me llegó la notificación de UniRoom. Bienvenido 🙌';
    }
    return '¡Gracias por tu mensaje! Te respondo en un momento 😊';
  }

  // ----------------------------------------------------------
  // VISITAS  (Q10)
  // ----------------------------------------------------------
  void agendarVisita(Propiedad p, DateTime fecha) {
    final Conversacion c = abrirConversacion(p);
    enviarMensaje(
      c,
      '📅 Solicitud de visita: ${formatoFecha(fecha)} a las ${formatoHora(fecha)}. ¿Te queda bien?',
    );
  }

  // ----------------------------------------------------------
  // PUBLICAR  (Q11)
  // ----------------------------------------------------------
  List<Propiedad> get misPublicaciones {
    final Usuario? u = usuarioActual;
    if (u == null) return [];
    return propiedades.where((p) => p.rentadorId == u.id).toList();
  }

  Propiedad publicarPropiedad({
    required Categoria categoria,
    required String titulo,
    required String descripcion,
    required String direccion,
    required String colonia,
    required String ciudad,
    required String entidad,
    required double precioMensual,
    required double deposito,
    required int habitaciones,
    required int banos,
    required int metros2,
    required bool amueblado,
    required bool aceptaCompartida,
    required int maxRoomies,
    required List<String> servicios,
    required List<Espacio> espacios,
  }) {
    final Universidad u = universidadActual;
    final int id = _nuevoId();
    final Propiedad nueva = Propiedad(
      id: id,
      rentadorId: usuarioActual!.id,
      categoria: categoria,
      titulo: titulo,
      descripcion: descripcion,
      direccion: direccion,
      colonia: colonia,
      ciudad: ciudad,
      entidad: entidad,
      // Ubicación aproximada (cerca de la universidad elegida)
      // hasta conectar un mapa para elegir el punto exacto.
      latitud: u.latitud + 0.006,
      longitud: u.longitud + 0.004,
      precioMensual: precioMensual,
      deposito: deposito,
      habitaciones: habitaciones,
      banos: banos,
      metros2: metros2,
      amueblado: amueblado,
      aceptaCompartida: aceptaCompartida,
      maxRoomies: aceptaCompartida ? maxRoomies : 1,
      servicios: servicios,
      espacios: espacios.isEmpty ? [Espacio.sala] : espacios,
      paleta: id % 4,
      calificacion: 0,
      numResenas: 0,
      fechaPublicacion: DateTime.now(),
    );
    propiedades.add(nueva);
    notifyListeners();
    return nueva;
  }

  void alternarDisponible(Propiedad p) {
    p.disponible = !p.disponible;
    notifyListeners();
  }

  // ----------------------------------------------------------
  // PAGOS DIGITALES  (Q12 / Q13)
  // ----------------------------------------------------------
  List<Pago> get misPagos {
    final Usuario? u = usuarioActual;
    if (u == null) return [];
    final List<Pago> lista = pagos.where((p) => p.usuarioId == u.id).toList();
    lista.sort((a, b) => b.fecha.compareTo(a.fecha));
    return lista;
  }

  Pago registrarPago({
    required Propiedad propiedad,
    required String concepto,
    required double monto,
    required MetodoPago metodo,
  }) {
    final int id = _nuevoId();
    final String referencia =
        'UR-${DateTime.now().year}-${id.toString().padLeft(6, '0')}';
    final Pago pago = Pago(
      id: id,
      usuarioId: usuarioActual!.id,
      propiedadId: propiedad.id,
      concepto: concepto,
      monto: monto,
      metodo: metodo.descripcion,
      referencia: referencia,
      fecha: DateTime.now(),
      // OXXO y SPEI quedan pendientes hasta que llega el dinero.
      estado: metodo.tipo == 'tarjeta' ? 'completado' : 'pendiente',
    );
    pagos.add(pago);
    notifyListeners();
    return pago;
  }

  // ----------------------------------------------------------
  // RENTA COMPARTIDA  (Q14 / Q15 / vista v_balance_roomies)
  // ----------------------------------------------------------
  RentaCompartida? get miRentaCompartida {
    final Usuario? u = usuarioActual;
    if (u == null) return null;
    if (_rentaCompartida.participantes.contains(u.id)) return _rentaCompartida;
    return null;
  }

  void agregarGasto({
    required String concepto,
    required double monto,
    required int pagadoPorId,
  }) {
    _rentaCompartida.gastos.add(GastoCompartido(
      id: _nuevoId(),
      concepto: concepto,
      monto: monto,
      pagadoPorId: pagadoPorId,
      fecha: DateTime.now(),
    ));
    notifyListeners();
  }

  /// Registra que un roomie le pagó a otro para quedar a mano.
  void saldarDeuda({required int deId, required int paraId, required double monto}) {
    _rentaCompartida.gastos.add(GastoCompartido(
      id: _nuevoId(),
      concepto: 'Pago a ${usuarioPorId(paraId).nombre}',
      monto: monto,
      pagadoPorId: deId,
      paraId: paraId,
      fecha: DateTime.now(),
    ));
    notifyListeners();
  }

  void eliminarGasto(GastoCompartido gasto) {
    _rentaCompartida.gastos.remove(gasto);
    notifyListeners();
  }
}

/// Instancia única que usan todas las pantallas.
final EstadoApp estado = EstadoApp();
