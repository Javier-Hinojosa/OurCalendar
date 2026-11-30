import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/evento.dart';

/// Acceso a la colección `eventos` de Firestore.
class EventosService {
  EventosService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _eventos =>
      _db.collection('eventos');

  /// Eventos del mes que contiene [mes], en tiempo real y ordenados por hora.
  Stream<List<Evento>> eventosDelMes(DateTime mes) => eventosEntre(
    DateTime(mes.year, mes.month),
    DateTime(mes.year, mes.month + 1),
  );

  /// Eventos del año de [fecha].
  Stream<List<Evento>> eventosDelAnio(DateTime fecha) =>
      eventosEntre(DateTime(fecha.year), DateTime(fecha.year + 1));

  /// Eventos con fecha en [inicio, fin), en tiempo real y ordenados por hora.
  Stream<List<Evento>> eventosEntre(DateTime inicio, DateTime fin) {
    return _eventos
        .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(inicio))
        .where('fecha', isLessThan: Timestamp.fromDate(fin))
        .orderBy('fecha')
        .snapshots()
        .map((snap) => snap.docs.map(Evento.fromFirestore).toList());
  }

  /// Eventos desde hoy en adelante (para programar recordatorios).
  Stream<List<Evento>> eventosProximos({int limite = 400}) => _eventos
      .where('fecha', isGreaterThanOrEqualTo: Timestamp.fromDate(Evento.hoy()))
      .orderBy('fecha')
      .limit(limite)
      .snapshots()
      .map((snap) => snap.docs.map(Evento.fromFirestore).toList());

  Future<void> crear(Evento evento) {
    _validarFecha(evento);
    return _eventos.add({
      ...evento.toFirestore(),
      'creadoEn': FieldValue.serverTimestamp(),
    });
  }

  Future<void> actualizar(Evento evento) {
    _validarFecha(evento);
    return _eventos.doc(evento.id).update({
      ...evento.toFirestore(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }

  static void _validarFecha(Evento evento) {
    if (Evento.esFechaPasada(evento.fecha)) {
      throw ArgumentError('No se pueden guardar fechas anteriores a hoy.');
    }
  }

  Future<void> eliminar(String id) => _eventos.doc(id).delete();
}
