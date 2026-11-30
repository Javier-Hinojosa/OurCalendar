import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';
import 'calendario_header.dart';

/// Rejilla de los 12 meses del año con el número de eventos de cada uno.
class VistaAnual extends StatelessWidget {
  const VistaAnual({
    super.key,
    required this.anio,
    required this.eventosPorMes,
    required this.onMes,
  });

  final int anio;

  /// mes (1-12) → número de eventos.
  final Map<int, int> eventosPorMes;
  final ValueChanged<int> onMes;

  @override
  Widget build(BuildContext context) {
    final hoy = DateTime.now();
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemCount: 12,
      itemBuilder: (context, i) {
        final mes = i + 1;
        final actual = hoy.year == anio && hoy.month == mes;
        final n = eventosPorMes[mes] ?? 0;
        return _TarjetaMes(
          nombre: capitalizar(
            DateFormat.MMM(
              'es',
            ).format(DateTime(anio, mes)).replaceAll('.', ''),
          ),
          eventos: n,
          actual: actual,
          onTap: () => onMes(mes),
        );
      },
    );
  }
}

class _TarjetaMes extends StatelessWidget {
  const _TarjetaMes({
    required this.nombre,
    required this.eventos,
    required this.actual,
    required this.onTap,
  });

  final String nombre;
  final int eventos;
  final bool actual;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = actual ? Colors.white : AppColors.texto;
    return Material(
      color: actual ? AppColors.coral : Colors.white,
      borderRadius: BorderRadius.circular(22),
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              nombre,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: actual
                    ? Colors.white.withValues(alpha: 0.25)
                    : (eventos > 0 ? AppColors.rosa : Colors.transparent),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                eventos == 0
                    ? 'Sin eventos'
                    : '$eventos evento${eventos == 1 ? '' : 's'}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: actual
                      ? Colors.white
                      : (eventos > 0
                            ? AppColors.coralOscuro
                            : AppColors.textoSuave),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
