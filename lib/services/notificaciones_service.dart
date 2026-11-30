import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/evento.dart';

/// Recordatorios locales: una notificación a las 8:00 am del día de cada
/// evento. Sólo funciona en Android; en el resto de plataformas no hace nada.
class NotificacionesService {
  NotificacionesService._();
  static final NotificacionesService instance = NotificacionesService._();

  /// Hora del aviso el día del evento.
  static const int horaAviso = 8;

  /// Android limita las alarmas por app (~500); dejamos margen.
  static const int maxProgramadas = 400;

  static bool get soportado =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static const _detalles = NotificationDetails(
    android: AndroidNotificationDetails(
      'recordatorios_eventos',
      'Recordatorios de eventos',
      channelDescription: 'Aviso a las 8:00 am el día de cada evento',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _listo = false;
  Future<void> _cola = Future.value();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Inicializa zona horaria y plugin, y pide los permisos necesarios
  /// (notificaciones en Android 13+ y alarmas exactas en Android 12+).
  Future<void> inicializar() async {
    if (!soportado || _listo) return;

    tzdata.initializeTimeZones();
    try {
      final zona = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zona.identifier));
    } catch (e) {
      debugPrint('No se pudo obtener la zona horaria local: $e');
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    final android = _android;
    await android?.requestNotificationsPermission();
    if (!(await android?.canScheduleExactNotifications() ?? false)) {
      await android?.requestExactAlarmsPermission();
    }
    _listo = true;
  }

  /// Momento del aviso para [fechaEvento]: ese mismo día a las 8:00 (hora local).
  static tz.TZDateTime momentoAviso(DateTime fechaEvento) => tz.TZDateTime(
    tz.local,
    fechaEvento.year,
    fechaEvento.month,
    fechaEvento.day,
    horaAviso,
  );

  /// Reemplaza todas las notificaciones programadas por las de [eventos].
  /// Se omiten los eventos cuyo aviso de las 8:00 ya pasó.
  /// Las llamadas se encolan para que no se pisen entre sí.
  Future<void> sincronizar(List<Evento> eventos) {
    if (!soportado) return Future.value();
    return _cola = _cola
        .then((_) => _sincronizar(eventos))
        .catchError((Object e) => debugPrint('Error al programar avisos: $e'));
  }

  Future<void> _sincronizar(List<Evento> eventos) async {
    if (!_listo) return;
    await _plugin.cancelAllPendingNotifications();

    final exactas = await _android?.canScheduleExactNotifications() ?? false;
    final modo = exactas
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final ahora = tz.TZDateTime.now(tz.local);

    var programadas = 0;
    for (final e in eventos) {
      if (programadas >= maxProgramadas) break;
      final aviso = momentoAviso(e.fecha);
      if (e.id == null || !aviso.isAfter(ahora)) continue;

      await _plugin.zonedSchedule(
        id: idNotificacion(e.id!),
        scheduledDate: aviso,
        title: 'Hoy: ${e.nombre}',
        body:
            '${DateFormat.Hm('es').format(e.fecha)} · ${e.lugar}\n'
            'Vestimenta: ${e.vestimentaTexto}',
        notificationDetails: _detalles,
        androidScheduleMode: modo,
        payload: e.id,
      );
      programadas++;
    }
  }

  /// Id entero estable (31 bits) a partir del id de Firestore (hash FNV-1a).
  static int idNotificacion(String docId) {
    var hash = 0x811c9dc5;
    for (final c in docId.codeUnits) {
      hash = ((hash ^ c) * 0x01000193) & 0xffffffff;
    }
    return hash & 0x7fffffff;
  }
}
