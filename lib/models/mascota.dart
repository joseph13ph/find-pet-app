import 'package:cloud_firestore/cloud_firestore.dart';

/// Tipo de reporte (filtros en la pantalla principal).
enum TipoMascota {
  perdida,
  encontrada,
}

/// Modelo equivalente al documento Kotlin / Firestore `mascotas`.
class Mascota {
  Mascota({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.usuario,
    required this.imagenUrl,
    this.ubicacion,
    required this.tipo,
    required this.fecha,
  });

  final String id;
  final String nombre;
  final String descripcion;
  final String usuario;
  final String imagenUrl;
  final String? ubicacion;
  final TipoMascota tipo;
  final DateTime fecha;

  /// Crea [Mascota] desde un mapa de Firestore y el id del documento.
  factory Mascota.fromFirestore(Map<String, dynamic> data, String id) {
    final String tipoStr = (data['tipo'] ?? TipoMascota.perdida.name).toString();
    final TipoMascota tipo = tipoStr == TipoMascota.encontrada.name
        ? TipoMascota.encontrada
        : TipoMascota.perdida;

    DateTime fecha = DateTime.now();
    final dynamic rawFecha = data['fecha'];
    if (rawFecha is Timestamp) {
      fecha = rawFecha.toDate();
    }

    return Mascota(
      id: id,
      nombre: (data['nombre'] ?? '').toString(),
      descripcion: (data['descripcion'] ?? '').toString(),
      usuario: (data['usuario'] ?? '').toString(),
      imagenUrl: (data['imagenUrl'] ?? '').toString(),
      ubicacion: data['ubicacion']?.toString(),
      tipo: tipo,
      fecha: fecha,
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'nombre': nombre,
      'descripcion': descripcion,
      'usuario': usuario,
      'imagenUrl': imagenUrl,
      if (ubicacion != null && ubicacion!.isNotEmpty) 'ubicacion': ubicacion,
      'tipo': tipo.name,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}
