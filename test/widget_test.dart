import 'package:OurCalendar/main.dart';
import 'package:OurCalendar/models/evento.dart';
import 'package:OurCalendar/services/eventos_service.dart';
import 'package:OurCalendar/services/notificaciones_service.dart';
import 'package:OurCalendar/utils/formato_hora.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

/// Firestore falso: falla si se llega a usar.
class _FirestoreNoUsado extends Fake implements FirebaseFirestore {}

void main() {
  group('Evento', () {
    test('serializa y muestra la vestimenta', () {
      final e = Evento(
        nombre: ' Boda ',
        lugar: 'Jardín',
        vestimenta: Vestimenta.otro,
        vestimentaDetalle: 'Gala',
        fecha: DateTime(2026, 12, 5, 18, 30),
      );
      final data = e.toFirestore();
      expect(data['nombre'], 'Boda');
      expect(data['vestimenta'], 'otro');
      expect(data['vestimentaDetalle'], 'Gala');
      expect(e.vestimentaTexto, 'Otro: Gala');
    });

    test('descarta el detalle si la vestimenta no es "otro"', () {
      final e = Evento(
        nombre: 'Junta',
        lugar: 'Oficina',
        vestimenta: Vestimenta.formal,
        vestimentaDetalle: 'ignorado',
        fecha: DateTime(2026, 12, 1, 9),
      );
      expect(e.toFirestore()['vestimentaDetalle'], isNull);
      expect(e.vestimentaTexto, 'Formal');
    });

    test('valor desconocido de vestimenta cae en "otro"', () {
      expect(Vestimenta.desdeTexto('xyz'), Vestimenta.otro);
      expect(Vestimenta.desdeTexto('formal'), Vestimenta.formal);
    });
  });

  group('Fechas pasadas', () {
    final ahora = DateTime(2026, 11, 30, 15, 45);

    test('ayer es pasado; hoy (a cualquier hora) y mañana no', () {
      expect(
        Evento.esFechaPasada(DateTime(2026, 11, 29, 23, 59), ahora: ahora),
        isTrue,
      );
      expect(
        Evento.esFechaPasada(DateTime(2026, 11, 30, 0, 0), ahora: ahora),
        isFalse,
      );
      expect(
        Evento.esFechaPasada(DateTime(2026, 12, 1, 9), ahora: ahora),
        isFalse,
      );
    });

    test('el servicio rechaza guardar un evento en fecha pasada', () {
      final pasado = Evento(
        nombre: 'Viejo',
        lugar: 'X',
        vestimenta: Vestimenta.informal,
        fecha: DateTime.now().subtract(const Duration(days: 2)),
      );
      // Valida antes de tocar Firestore, así que no requiere Firebase.
      expect(
        () => EventosService(firestore: _FirestoreNoUsado()).crear(pasado),
        throwsArgumentError,
      );
    });
  });

  group('Formato de 12 horas', () {
    setUpAll(() => initializeDateFormatting('es'));

    test('mañana, tarde, mediodía y medianoche', () {
      // intl usa espacios de no separación (U+00A0 / U+202F).
      String norm(String s) => s.replaceAll(RegExp(r'\s'), ' ');
      expect(norm(formatoHora(DateTime(2026, 12, 1, 9, 5))), '9:05 a. m.');
      expect(norm(formatoHora(DateTime(2026, 12, 1, 18, 30))), '6:30 p. m.');
      expect(norm(formatoHora(DateTime(2026, 12, 1, 12))), '12:00 p. m.');
      expect(norm(formatoHora(DateTime(2026, 12, 1, 0, 15))), '12:15 a. m.');
    });
  });

  group('Notificaciones', () {
    setUpAll(tzdata.initializeTimeZones);

    test('el aviso es a las 8:00 del día del evento', () {
      final aviso = NotificacionesService.momentoAviso(
        DateTime(2026, 12, 24, 21, 30),
      );
      expect(
        [aviso.year, aviso.month, aviso.day, aviso.hour, aviso.minute],
        [2026, 12, 24, 8, 0],
      );
    });

    test('id de notificación estable y positivo', () {
      final a = NotificacionesService.idNotificacion('AbC123xyz');
      expect(a, NotificacionesService.idNotificacion('AbC123xyz'));
      expect(a, isNot(NotificacionesService.idNotificacion('AbC123xyZ')));
      expect(a, inInclusiveRange(0, 0x7fffffff));
    });
  });

  testWidgets('muestra aviso cuando Firebase no está configurado', (
    tester,
  ) async {
    await initializeDateFormatting('es');
    await tester.pumpWidget(
      const CalendarioApp(errorFirebase: 'Falta configurar Firebase.'),
    );
    expect(find.text('Falta configurar Firebase.'), findsOneWidget);
  });
}
