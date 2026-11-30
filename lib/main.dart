import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'firebase_options.dart';
import 'screens/calendario_screen.dart';
import 'services/eventos_service.dart';
import 'services/notificaciones_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');

  Object? errorFirebase;
  final opciones = DefaultFirebaseOptions.currentPlatform;
  if (opciones.apiKey == 'REEMPLAZAR') {
    errorFirebase =
        'Falta configurar Firebase.\n\n'
        'Ejecuta en la carpeta del proyecto:\n'
        'flutterfire configure --project=${DefaultFirebaseOptions.projectId}';
  } else {
    try {
      await Firebase.initializeApp(options: opciones);
    } catch (e) {
      errorFirebase = e;
    }
  }

  runApp(CalendarioApp(errorFirebase: errorFirebase));

  if (errorFirebase == null) unawaited(_iniciarRecordatorios());
}

/// Android: pide permisos y mantiene programado un aviso a las 8:00 am del
/// día de cada evento futuro. Se resincroniza con cada cambio en Firestore,
/// así que también avisa de eventos creados desde otros dispositivos.
Future<void> _iniciarRecordatorios() async {
  if (!NotificacionesService.soportado) return;
  final notificaciones = NotificacionesService.instance;
  await notificaciones.inicializar();
  EventosService().eventosProximos().listen(
    notificaciones.sincronizar,
    onError: (Object e) => debugPrint('Error al leer eventos próximos: $e'),
  );
}

class CalendarioApp extends StatelessWidget {
  const CalendarioApp({super.key, this.errorFirebase});

  final Object? errorFirebase;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calendario online',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: errorFirebase == null
          ? const CalendarioScreen()
          : _ErrorConfiguracion(mensaje: '$errorFirebase'),
    );
  }
}

class _ErrorConfiguracion extends StatelessWidget {
  const _ErrorConfiguracion({required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 56),
              const SizedBox(height: 16),
              SelectableText(mensaje, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
