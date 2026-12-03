import 'package:flutter/material.dart';

// ------------------------------------------------------------
// MODELOS DE DATOS
// Cada clase corresponde a una tabla de la base de datos
// (ver base_de_datos/01_esquema_uniroom.sql).
// ------------------------------------------------------------

/// Tabla: categorias
enum Categoria { departamento, habitacion, casa, roomie }

extension CategoriaInfo on Categoria {
  int get idBd => index + 1;

  String get plural => switch (this) {
        Categoria.departamento => 'Departamentos',
        Categoria.habitacion => 'Habitaciones',
        Categoria.casa => 'Casas',
        Categoria.roomie => 'Roomies',
      };

  String get singular => switch (this) {
        Categoria.departamento => 'Departamento',
        Categoria.habitacion => 'Habitación',
        Categoria.casa => 'Casa',
        Categoria.roomie => 'Roomie',
      };

  IconData get icono => switch (this) {
        Categoria.departamento => Icons.apartment_outlined,
        Categoria.habitacion => Icons.bed_outlined,
        Categoria.casa => Icons.home_outlined,
        Categoria.roomie => Icons.people_outline,
      };
}

/// Tabla: recorridos_virtuales (columna espacio)
enum Espacio { fachada, sala, recamara, cocina, bano, estudio }

extension EspacioInfo on Espacio {
  String get nombre => switch (this) {
        Espacio.fachada => 'Fachada',
        Espacio.sala => 'Sala',
        Espacio.recamara => 'Recámara',
        Espacio.cocina => 'Cocina',
        Espacio.bano => 'Baño',
        Espacio.estudio => 'Zona de estudio',
      };

  IconData get icono => switch (this) {
        Espacio.fachada => Icons.home_work_outlined,
        Espacio.sala => Icons.weekend_outlined,
        Espacio.recamara => Icons.bed_outlined,
        Espacio.cocina => Icons.kitchen_outlined,
        Espacio.bano => Icons.bathtub_outlined,
        Espacio.estudio => Icons.desk_outlined,
      };
}

/// Tabla: universidades
class Universidad {
  final int id;
  final String nombre;
  final String siglas;
  final String campus;
  final String ciudad;
  final double latitud;
  final double longitud;

  const Universidad({
    required this.id,
    required this.nombre,
    required this.siglas,
    required this.campus,
    required this.ciudad,
    required this.latitud,
    required this.longitud,
  });
}

enum TipoUsuario { estudiante, rentador }

/// Tabla: usuarios
class Usuario {
  final int id;
  final String nombre;
  final String apellidos;
  final String correo;
  final String telefono;
  final TipoUsuario tipo;
  final int? universidadId;
  final bool verificado;

  const Usuario({
    required this.id,
    required this.nombre,
    required this.apellidos,
    required this.correo,
    required this.telefono,
    required this.tipo,
    this.universidadId,
    this.verificado = false,
  });

  String get nombreCompleto => '$nombre $apellidos'.trim();

  String get nombreCorto {
    if (apellidos.isEmpty) return nombre;
    return '$nombre ${apellidos[0]}.';
  }

  String get iniciales {
    final String a = nombre.isNotEmpty ? nombre[0] : '';
    final String b = apellidos.isNotEmpty ? apellidos[0] : '';
    return (a + b).toUpperCase();
  }
}

/// Tablas: propiedades + propiedad_servicio + recorridos_virtuales + resenas
class Propiedad {
  final int id;
  final int rentadorId;
  final Categoria categoria;
  final String titulo;
  final String descripcion;
  final String direccion;
  final String colonia;
  final String ciudad;
  final String entidad; // estado de la república
  final double latitud;
  final double longitud;
  final double precioMensual;
  final double deposito;
  final int habitaciones;
  final int banos;
  final int metros2;
  final bool amueblado;
  final bool aceptaCompartida;
  final int maxRoomies;
  final List<String> servicios;
  final List<Espacio> espacios;
  final int paleta; // estilo de la ilustración
  final double calificacion;
  final int numResenas;
  final DateTime fechaPublicacion;
  bool disponible;

  Propiedad({
    required this.id,
    required this.rentadorId,
    required this.categoria,
    required this.titulo,
    required this.descripcion,
    required this.direccion,
    required this.colonia,
    required this.ciudad,
    required this.entidad,
    required this.latitud,
    required this.longitud,
    required this.precioMensual,
    required this.deposito,
    required this.habitaciones,
    required this.banos,
    required this.metros2,
    required this.amueblado,
    required this.aceptaCompartida,
    required this.maxRoomies,
    required this.servicios,
    required this.espacios,
    required this.paleta,
    required this.calificacion,
    required this.numResenas,
    required this.fechaPublicacion,
    this.disponible = true,
  });

  String get periodo =>
      categoria == Categoria.roomie ? ' / persona' : ' / mes';

  String get ubicacion => '$colonia, $ciudad';

  Espacio get portada => espacios.isNotEmpty ? espacios.first : Espacio.sala;
}

/// Tabla: mensajes
class Mensaje {
  final int id;
  final int remitenteId;
  final String contenido;
  final DateTime fecha;
  bool leido;

  Mensaje({
    required this.id,
    required this.remitenteId,
    required this.contenido,
    required this.fecha,
    this.leido = true,
  });
}

/// Tabla: conversaciones
class Conversacion {
  final int id;
  final int propiedadId;
  final int estudianteId;
  final int rentadorId;
  final List<Mensaje> mensajes;

  Conversacion({
    required this.id,
    required this.propiedadId,
    required this.estudianteId,
    required this.rentadorId,
    required this.mensajes,
  });

  Mensaje? get ultimo => mensajes.isEmpty ? null : mensajes.last;
}

/// Tabla: metodos_pago
class MetodoPago {
  final int id;
  final String tipo; // tarjeta | spei | oxxo
  final String alias;
  final String? ultimos4;

  const MetodoPago({
    required this.id,
    required this.tipo,
    required this.alias,
    this.ultimos4,
  });

  String get descripcion =>
      ultimos4 == null ? alias : '$alias •••• $ultimos4';

  IconData get icono => switch (tipo) {
        'tarjeta' => Icons.credit_card,
        'spei' => Icons.account_balance_outlined,
        _ => Icons.storefront_outlined,
      };
}

/// Tabla: pagos
class Pago {
  final int id;
  final int usuarioId;
  final int propiedadId;
  final String concepto;
  final double monto;
  final String metodo;
  final String referencia;
  final DateTime fecha;
  final String estado; // completado | pendiente

  const Pago({
    required this.id,
    required this.usuarioId,
    required this.propiedadId,
    required this.concepto,
    required this.monto,
    required this.metodo,
    required this.referencia,
    required this.fecha,
    required this.estado,
  });
}

/// Tabla: gastos_compartidos
class GastoCompartido {
  final int id;
  final String concepto;
  final double monto;
  final int pagadoPorId;
  final DateTime fecha;

  /// Si tiene valor, no es un gasto sino un pago entre roomies
  /// (pagadoPorId le transfiere a paraId para quedar a mano).
  final int? paraId;

  const GastoCompartido({
    required this.id,
    required this.concepto,
    required this.monto,
    required this.pagadoPorId,
    required this.fecha,
    this.paraId,
  });

  bool get esTransferencia => paraId != null;

  IconData get icono {
    if (esTransferencia) return Icons.swap_horiz;
    final String c = concepto.toLowerCase();
    if (c.contains('luz')) return Icons.bolt_outlined;
    if (c.contains('agua')) return Icons.water_drop_outlined;
    if (c.contains('internet') || c.contains('wi')) return Icons.wifi;
    if (c.contains('gas')) return Icons.local_fire_department_outlined;
    if (c.contains('súper') || c.contains('super') || c.contains('despensa')) {
      return Icons.shopping_cart_outlined;
    }
    if (c.contains('limpieza')) return Icons.cleaning_services_outlined;
    return Icons.receipt_long_outlined;
  }
}

/// Tablas: rentas + renta_participantes
class RentaCompartida {
  final int id;
  final int propiedadId;
  final double montoMensual;
  final List<int> participantes;
  final List<GastoCompartido> gastos;

  RentaCompartida({
    required this.id,
    required this.propiedadId,
    required this.montoMensual,
    required this.participantes,
    required this.gastos,
  });
}

/// Íconos de los servicios (tabla: servicios)
IconData iconoServicio(String servicio) {
  final String s = servicio.toLowerCase();
  if (s.contains('wi-fi') || s.contains('internet')) return Icons.wifi;
  if (s.contains('agua')) return Icons.water_drop_outlined;
  if (s.contains('luz')) return Icons.bolt_outlined;
  if (s.contains('gas')) return Icons.local_fire_department_outlined;
  if (s.contains('lavander')) return Icons.local_laundry_service_outlined;
  if (s.contains('estacionamiento')) return Icons.local_parking_outlined;
  if (s.contains('cocina')) return Icons.kitchen_outlined;
  if (s.contains('aire')) return Icons.ac_unit;
  if (s.contains('seguridad')) return Icons.shield_outlined;
  if (s.contains('mascota')) return Icons.pets_outlined;
  if (s.contains('limpieza')) return Icons.cleaning_services_outlined;
  return Icons.check_circle_outline;
}

const List<String> serviciosDisponibles = [
  'Wi-Fi',
  'Agua',
  'Luz',
  'Gas',
  'Lavandería',
  'Estacionamiento',
  'Cocina equipada',
  'Aire acondicionado',
  'Seguridad 24/7',
  'Acepta mascotas',
  'Limpieza semanal',
];
