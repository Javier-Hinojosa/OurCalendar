import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Hora en formato de 12 horas: "9:05 a. m.", "6:30 p. m.".
String formatoHora(DateTime fecha) => DateFormat('h:mm a', 'es').format(fecha);

/// Igual que [formatoHora] pero para un [TimeOfDay].
String formatoHoraDelDia(TimeOfDay hora) =>
    formatoHora(DateTime(2000, 1, 1, hora.hour, hora.minute));

/// Abre el selector de hora en modo 12 horas (con a. m./p. m.), en español,
/// aunque el teléfono esté configurado en 24 horas.
Future<TimeOfDay?> elegirHora12(BuildContext context, TimeOfDay inicial) {
  return showTimePicker(
    context: context,
    initialTime: inicial,
    builder: (context, child) => Localizations.override(
      context: context,
      // es_US es la variante en español de Flutter que usa reloj de 12 h.
      locale: const Locale('es', 'US'),
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
        child: child!,
      ),
    ),
  );
}
