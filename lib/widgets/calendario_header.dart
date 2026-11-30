import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_theme.dart';

String capitalizar(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Tarjeta blanca superior: "Calendario", mes en negrita + año, y flechas.
class CalendarioHeader extends StatelessWidget {
  const CalendarioHeader({
    super.key,
    required this.fecha,
    required this.modoAnual,
    required this.onAnterior,
    required this.onSiguiente,
    this.onHoy,
  });

  final DateTime fecha;
  final bool modoAnual;
  final VoidCallback onAnterior;
  final VoidCallback onSiguiente;

  /// Si no es null se muestra el atajo "Hoy".
  final VoidCallback? onHoy;

  @override
  Widget build(BuildContext context) {
    const grande = TextStyle(
      fontSize: 30,
      height: 1.1,
      fontWeight: FontWeight.w800,
      color: AppColors.texto,
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 16, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppColors.sombra(),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Calendario',
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (onHoy != null) ...[
                      const SizedBox(width: 8),
                      _ChipHoy(onTap: onHoy!),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      if (!modoAnual)
                        TextSpan(
                          text:
                              '${capitalizar(DateFormat.MMMM('es').format(fecha))} ',
                        ),
                      TextSpan(
                        text: '${fecha.year}',
                        style: modoAnual
                            ? null
                            : const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w400,
                              ),
                      ),
                    ],
                  ),
                  style: grande,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          BotonCircular(
            icono: Icons.chevron_left,
            tooltip: modoAnual ? 'Año anterior' : 'Mes anterior',
            onTap: onAnterior,
          ),
          const SizedBox(width: 8),
          BotonCircular(
            icono: Icons.chevron_right,
            tooltip: modoAnual ? 'Año siguiente' : 'Mes siguiente',
            onTap: onSiguiente,
          ),
        ],
      ),
    );
  }
}

class BotonCircular extends StatelessWidget {
  const BotonCircular({
    super.key,
    required this.icono,
    required this.onTap,
    this.tooltip,
  });

  final IconData icono;
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: AppColors.rosa,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.coralSuave, width: 1.2),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(icono, size: 20, color: AppColors.coral),
          ),
        ),
      ),
    );
  }
}

class _ChipHoy extends StatelessWidget {
  const _ChipHoy({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.rosa,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          child: Text(
            'Hoy',
            style: TextStyle(
              color: AppColors.coralOscuro,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// Selector tipo píldora MES / AÑO.
class SelectorVista extends StatelessWidget {
  const SelectorVista({
    super.key,
    required this.modoAnual,
    required this.onCambio,
  });

  final bool modoAnual;
  final ValueChanged<bool> onCambio;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.rosaMedio,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Row(
        children: [
          Expanded(
            child: _OpcionVista(
              texto: 'MES',
              seleccionada: !modoAnual,
              onTap: () => onCambio(false),
            ),
          ),
          Expanded(
            child: _OpcionVista(
              texto: 'AÑO',
              seleccionada: modoAnual,
              onTap: () => onCambio(true),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpcionVista extends StatelessWidget {
  const _OpcionVista({
    required this.texto,
    required this.seleccionada,
    required this.onTap,
  });

  final String texto;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: seleccionada,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: seleccionada ? AppColors.coral : Colors.transparent,
            borderRadius: BorderRadius.circular(23),
            boxShadow: seleccionada ? AppColors.sombra(0.3) : null,
          ),
          child: Text(
            texto,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.4,
              color: seleccionada ? Colors.white : AppColors.coralOscuro,
            ),
          ),
        ),
      ),
    );
  }
}
