import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/// Catálogo de vestimenta para un evento.
enum Vestimenta {
  // Tonos suaves que combinan con la paleta coral/rosa.
  informal('Informal', Icons.checkroom, Color(0xFF3FA796)),
  formal('Formal', Icons.business_center, Color(0xFF6466C9)),
  otro('Otro', Icons.style, Color(0xFFE38B2C));

  const Vestimenta(this.etiqueta, this.icono, this.color);

  final String etiqueta;
  final IconData icono;
  final Color color;

  static Vestimenta desdeTexto(String? valor) => Vestimenta.values.firstWhere(
    (v) => v.name == valor,
    orElse: () => Vestimenta.otro,
  );
}

class Evento {
  const Evento({
    this.id,
    required this.nombre,
    required this.lugar,
    required this.vestimenta,
    this.vestimentaDetalle,
    required this.fecha,
  });

  final String? id;
  final String nombre;
  final String lugar;
  final Vestimenta vestimenta;

  /// Descripción libre cuando la vestimenta es [Vestimenta.otro].
  final String? vestimentaDetalle;

  /// Fecha y hora del evento.
  final DateTime fecha;

  /// Inicio del día de hoy (00:00 hora local).
  static DateTime hoy([DateTime? ahora]) {
    final a = ahora ?? DateTime.now();
    return DateTime(a.year, a.month, a.day);
  }

  /// true si [fecha] cae en un día anterior a hoy. Esas fechas no se guardan.
  static bool esFechaPasada(DateTime fecha, {DateTime? ahora}) =>
      DateTime(fecha.year, fecha.month, fecha.day).isBefore(hoy(ahora));

  String get vestimentaTexto =>
      vestimenta == Vestimenta.otro &&
          (vestimentaDetalle?.trim().isNotEmpty ?? false)
      ? 'Otro: ${vestimentaDetalle!.trim()}'
      : vestimenta.etiqueta;

  factory Evento.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const {};
    return Evento(
      id: doc.id,
      nombre: data['nombre'] as String? ?? '',
      lugar: data['lugar'] as String? ?? '',
      vestimenta: Vestimenta.desdeTexto(data['vestimenta'] as String?),
      vestimentaDetalle: data['vestimentaDetalle'] as String?,
      fecha: (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'nombre': nombre.trim(),
    'lugar': lugar.trim(),
    'vestimenta': vestimenta.name,
    'vestimentaDetalle': vestimenta == Vestimenta.otro
        ? vestimentaDetalle?.trim()
        : null,
    'fecha': Timestamp.fromDate(fecha),
  };
}
