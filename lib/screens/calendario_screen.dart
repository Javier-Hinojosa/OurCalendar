import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/evento.dart';
import '../services/eventos_service.dart';
import '../theme/app_theme.dart';
import '../widgets/calendario_header.dart';
import '../widgets/evento_form.dart';
import '../widgets/vista_anual.dart';

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key, this.servicio});

  final EventosService? servicio;

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  late final EventosService _servicio = widget.servicio ?? EventosService();

  bool _modoAnual = false;
  DateTime _mesVisible = DateTime.now();
  DateTime _diaSeleccionado = DateUtils.dateOnly(DateTime.now());

  StreamSubscription<List<Evento>>? _sub;
  String? _rangoEscuchado;
  List<Evento> _eventos = const [];
  Map<DateTime, List<Evento>> _porDia = const {};
  bool _cargando = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _escuchar();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  /// Escucha el mes visible (vista MES) o el año completo (vista AÑO).
  void _escuchar() {
    final rango = _modoAnual
        ? 'A${_mesVisible.year}'
        : 'M${_mesVisible.year}-${_mesVisible.month}';
    if (rango == _rangoEscuchado) return;
    _rangoEscuchado = rango;

    _sub?.cancel();
    setState(() {
      _cargando = true;
      _error = null;
    });
    final stream = _modoAnual
        ? _servicio.eventosDelAnio(_mesVisible)
        : _servicio.eventosDelMes(_mesVisible);
    _sub = stream.listen(
      (eventos) {
        final mapa = <DateTime, List<Evento>>{};
        for (final e in eventos) {
          mapa.putIfAbsent(DateUtils.dateOnly(e.fecha), () => []).add(e);
        }
        setState(() {
          _eventos = eventos;
          _porDia = mapa;
          _cargando = false;
        });
      },
      onError: (Object e) => setState(() {
        _error = e;
        _cargando = false;
      }),
    );
  }

  List<Evento> _eventosDe(DateTime dia) =>
      _porDia[DateUtils.dateOnly(dia)] ?? const [];

  Map<int, int> get _eventosPorMes {
    final conteo = <int, int>{};
    for (final e in _eventos) {
      conteo.update(e.fecha.month, (n) => n + 1, ifAbsent: () => 1);
    }
    return conteo;
  }

  // ---------- Navegación ----------

  void _mover(int delta) {
    setState(() {
      _mesVisible = _modoAnual
          ? DateTime(_mesVisible.year + delta, _mesVisible.month)
          : DateTime(_mesVisible.year, _mesVisible.month + delta);
      _ajustarSeleccion();
    });
    _escuchar();
  }

  /// Si el día seleccionado no está en el mes visible, selecciona hoy
  /// (si es ese mes) o el día 1.
  void _ajustarSeleccion() {
    if (_modoAnual || DateUtils.isSameMonth(_diaSeleccionado, _mesVisible)) {
      return;
    }
    final hoy = DateUtils.dateOnly(DateTime.now());
    _diaSeleccionado = DateUtils.isSameMonth(hoy, _mesVisible)
        ? hoy
        : DateTime(_mesVisible.year, _mesVisible.month);
  }

  void _irAHoy() {
    final hoy = DateUtils.dateOnly(DateTime.now());
    setState(() {
      _diaSeleccionado = hoy;
      _mesVisible = hoy;
    });
    _escuchar();
  }

  void _cambiarModo(bool anual) {
    if (anual == _modoAnual) return;
    setState(() {
      _modoAnual = anual;
      _ajustarSeleccion();
    });
    _escuchar();
  }

  void _abrirMes(int mes) {
    setState(() {
      _modoAnual = false;
      _mesVisible = DateTime(_mesVisible.year, mes);
      _ajustarSeleccion();
    });
    _escuchar();
  }

  bool get _fueraDeHoy {
    final hoy = DateTime.now();
    return _modoAnual
        ? _mesVisible.year != hoy.year
        : !DateUtils.isSameMonth(_mesVisible, hoy) ||
              !DateUtils.isSameDay(_diaSeleccionado, hoy);
  }

  // ---------- Acciones ----------

  Future<void> _crear() async {
    final nuevo = await mostrarFormularioEvento(context, dia: _diaSeleccionado);
    if (nuevo == null) return;
    await _ejecutar(() => _servicio.crear(nuevo), 'Evento creado');
  }

  Future<void> _editar(Evento evento) async {
    final editado = await mostrarFormularioEvento(
      context,
      dia: evento.fecha,
      existente: evento,
    );
    if (editado == null) return;
    await _ejecutar(() => _servicio.actualizar(editado), 'Evento actualizado');
  }

  Future<void> _eliminar(Evento evento) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar evento'),
        content: Text('¿Eliminar "${evento.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _ejecutar(() => _servicio.eliminar(evento.id!), 'Evento eliminado');
    }
  }

  Future<void> _ejecutar(Future<void> Function() accion, String mensaje) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await accion();
      messenger.showSnackBar(SnackBar(content: Text(mensaje)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // ---------- UI ----------

  @override
  Widget build(BuildContext context) {
    final eventosDia = _eventosDe(_diaSeleccionado);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.fondo),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _crear,
            icon: const Icon(Icons.add),
            label: const Text(
              'Nuevo evento',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          body: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      sliver: SliverList.list(
                        children: [
                          CalendarioHeader(
                            fecha: _mesVisible,
                            modoAnual: _modoAnual,
                            onAnterior: () => _mover(-1),
                            onSiguiente: () => _mover(1),
                            onHoy: _fueraDeHoy ? _irAHoy : null,
                          ),
                          const SizedBox(height: 20),
                          SelectorVista(
                            modoAnual: _modoAnual,
                            onCambio: _cambiarModo,
                          ),
                          SizedBox(
                            height: 14,
                            child: _cargando
                                ? const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 40,
                                      vertical: 6,
                                    ),
                                    child: LinearProgressIndicator(
                                      minHeight: 2,
                                      backgroundColor: Colors.transparent,
                                    ),
                                  )
                                : null,
                          ),
                        ],
                      ),
                    ),
                    if (_modoAnual)
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                        sliver: VistaAnual(
                          anio: _mesVisible.year,
                          eventosPorMes: _eventosPorMes,
                          onMes: _abrirMes,
                        ),
                      )
                    else ...[
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        sliver: SliverToBoxAdapter(child: _calendario()),
                      ),
                      SliverToBoxAdapter(child: _tituloDia(eventosDia.length)),
                      _listaEventos(eventosDia),
                      const SliverToBoxAdapter(child: SizedBox(height: 110)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _calendario() {
    const base = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: AppColors.texto,
    );

    return TableCalendar<Evento>(
      locale: 'es_ES',
      headerVisible: false,
      firstDay: DateTime(2000),
      lastDay: DateTime(2100, 12, 31),
      focusedDay: _mesVisible,
      calendarFormat: CalendarFormat.month,
      availableCalendarFormats: const {CalendarFormat.month: 'Mes'},
      availableGestures: AvailableGestures.horizontalSwipe,
      startingDayOfWeek: StartingDayOfWeek.sunday,
      weekendDays: const [DateTime.sunday],
      rowHeight: 48,
      daysOfWeekHeight: 34,
      selectedDayPredicate: (d) => isSameDay(d, _diaSeleccionado),
      eventLoader: _eventosDe,
      onDaySelected: (seleccionado, enfocado) => setState(() {
        _diaSeleccionado = DateUtils.dateOnly(seleccionado);
        _mesVisible = enfocado;
      }),
      onPageChanged: (enfocado) {
        setState(() {
          _mesVisible = enfocado;
          _ajustarSeleccion();
        });
        _escuchar();
      },
      daysOfWeekStyle: DaysOfWeekStyle(
        dowTextFormatter: (dia, _) =>
            const ['L', 'M', 'X', 'J', 'V', 'S', 'D'][dia.weekday - 1],
        weekdayStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.texto,
        ),
        weekendStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: AppColors.coral,
        ),
      ),
      calendarStyle: CalendarStyle(
        cellMargin: const EdgeInsets.all(5),
        defaultTextStyle: base,
        weekendTextStyle: base.copyWith(color: AppColors.coral),
        outsideTextStyle: base.copyWith(color: AppColors.fueraDeMes),
        todayDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.coral, width: 1.5),
        ),
        todayTextStyle: base.copyWith(
          color: AppColors.coralOscuro,
          fontWeight: FontWeight.w800,
        ),
        selectedDecoration: BoxDecoration(
          color: AppColors.coralSuave,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.coralOscuro, width: 2),
          boxShadow: AppColors.sombra(0.35),
        ),
        selectedTextStyle: base.copyWith(
          color: AppColors.texto,
          fontWeight: FontWeight.w800,
        ),
      ),
      calendarBuilders: CalendarBuilders(
        markerBuilder: (context, dia, eventos) {
          if (eventos.isEmpty) return null;
          return Positioned(
            bottom: 1,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final e in eventos.take(3))
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: e.vestimenta.color,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _tituloDia(int cantidad) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              capitalizar(DateFormat.MMMMEEEEd('es').format(_diaSeleccionado)),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.texto,
              ),
            ),
          ),
          if (cantidad > 0)
            Text(
              '$cantidad evento${cantidad == 1 ? '' : 's'}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.coralOscuro,
              ),
            ),
        ],
      ),
    );
  }

  Widget _listaEventos(List<Evento> eventos) {
    if (_error != null) {
      return SliverToBoxAdapter(
        child: _Mensaje(
          icono: Icons.cloud_off,
          titulo: 'No se pudieron cargar los eventos',
          detalle: '$_error',
        ),
      );
    }
    if (eventos.isEmpty) {
      final pasado = Evento.esFechaPasada(_diaSeleccionado);
      return SliverToBoxAdapter(
        child: _Mensaje(
          icono: Icons.event_available,
          titulo: 'Sin eventos este día',
          detalle: pasado ? null : 'Toca "Nuevo evento" para crear uno',
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList.separated(
        itemCount: eventos.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) => _TarjetaEvento(
          evento: eventos[i],
          onTap: () => _editar(eventos[i]),
          onEliminar: () => _eliminar(eventos[i]),
        ),
      ),
    );
  }
}

class _TarjetaEvento extends StatelessWidget {
  const _TarjetaEvento({
    required this.evento,
    required this.onTap,
    required this.onEliminar,
  });

  final Evento evento;
  final VoidCallback onTap;
  final VoidCallback onEliminar;

  @override
  Widget build(BuildContext context) {
    final v = evento.vestimenta;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppColors.sombra(0.08),
      ),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
            child: Row(
              children: [
                SizedBox(
                  width: 58,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateFormat('h:mm', 'es').format(evento.fecha),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.coral,
                        ),
                      ),
                      Text(
                        DateFormat('a', 'es').format(evento.fecha),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.coralSuave,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1.5,
                  height: 52,
                  margin: const EdgeInsets.only(right: 14),
                  color: AppColors.rosaMedio,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        evento.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.texto,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.place_outlined,
                            size: 15,
                            color: AppColors.textoSuave,
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              evento.lugar,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textoSuave,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: v.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(v.icono, size: 14, color: v.color),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                evento.vestimentaTexto,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: v.color,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  icon: const Icon(
                    Icons.delete_outline,
                    color: AppColors.textoSuave,
                  ),
                  onPressed: onEliminar,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Mensaje extends StatelessWidget {
  const _Mensaje({required this.icono, required this.titulo, this.detalle});

  final IconData icono;
  final String titulo;
  final String? detalle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 20, 32, 0),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(icono, size: 30, color: AppColors.coralSuave),
          ),
          const SizedBox(height: 12),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.texto,
            ),
          ),
          if (detalle != null) ...[
            const SizedBox(height: 4),
            Text(
              detalle!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.textoSuave),
            ),
          ],
        ],
      ),
    );
  }
}
