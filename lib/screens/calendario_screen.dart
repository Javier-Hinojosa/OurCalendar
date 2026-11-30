import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/evento.dart';
import '../services/eventos_service.dart';
import '../widgets/evento_form.dart';

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key, this.servicio});

  final EventosService? servicio;

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  late final EventosService _servicio = widget.servicio ?? EventosService();

  DateTime _mesVisible = DateTime.now();
  DateTime _diaSeleccionado = DateUtils.dateOnly(DateTime.now());

  StreamSubscription<List<Evento>>? _sub;
  Map<DateTime, List<Evento>> _porDia = {};
  bool _cargando = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _escucharMes(_mesVisible);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  void _escucharMes(DateTime mes) {
    _sub?.cancel();
    setState(() {
      _cargando = true;
      _error = null;
    });
    _sub = _servicio.eventosDelMes(mes).listen(
      (eventos) {
        final mapa = <DateTime, List<Evento>>{};
        for (final e in eventos) {
          mapa.putIfAbsent(DateUtils.dateOnly(e.fecha), () => []).add(e);
        }
        setState(() {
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final eventosDia = _eventosDe(_diaSeleccionado);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario de eventos'),
        actions: [
          IconButton(
            tooltip: 'Hoy',
            icon: const Icon(Icons.today),
            onPressed: () {
              final hoy = DateUtils.dateOnly(DateTime.now());
              final cambiaMes = !DateUtils.isSameMonth(hoy, _mesVisible);
              setState(() {
                _diaSeleccionado = hoy;
                _mesVisible = hoy;
              });
              if (cambiaMes) _escucharMes(hoy);
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _crear,
        icon: const Icon(Icons.add),
        label: const Text('Evento'),
      ),
      body: Column(
        children: [
          TableCalendar<Evento>(
            locale: 'es_ES',
            firstDay: DateTime(2000),
            lastDay: DateTime(2100, 12, 31),
            focusedDay: _mesVisible,
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: const {CalendarFormat.month: 'Mes'},
            startingDayOfWeek: StartingDayOfWeek.monday,
            selectedDayPredicate: (d) => isSameDay(d, _diaSeleccionado),
            eventLoader: _eventosDe,
            onDaySelected: (seleccionado, enfocado) => setState(() {
              _diaSeleccionado = DateUtils.dateOnly(seleccionado);
              _mesVisible = enfocado;
            }),
            onPageChanged: (enfocado) {
              _mesVisible = enfocado;
              _escucharMes(enfocado);
            },
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              todayTextStyle: TextStyle(color: scheme.onPrimaryContainer),
              selectedDecoration: BoxDecoration(
                color: scheme.primary,
                shape: BoxShape.circle,
              ),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, dia, eventos) {
                if (eventos.isEmpty) return null;
                return Positioned(
                  bottom: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final e in eventos.take(3))
                        Container(
                          width: 6,
                          height: 6,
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
          ),
          if (_cargando) const LinearProgressIndicator(minHeight: 2),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                toBeginningOfSentenceCase(
                  DateFormat.yMMMMEEEEd('es').format(_diaSeleccionado),
                  'es',
                ),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
          Expanded(child: _listaEventos(eventosDia)),
        ],
      ),
    );
  }

  Widget _listaEventos(List<Evento> eventos) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No se pudieron cargar los eventos:\n$_error',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (eventos.isEmpty) {
      return const Center(child: Text('Sin eventos este día'));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: eventos.length,
      itemBuilder: (context, i) {
        final e = eventos[i];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: e.vestimenta.color.withValues(alpha: 0.15),
              foregroundColor: e.vestimenta.color,
              child: Icon(e.vestimenta.icono),
            ),
            title: Text(e.nombre),
            subtitle: Text(
              '${DateFormat.Hm('es').format(e.fecha)} · ${e.lugar}\n'
              'Vestimenta: ${e.vestimentaTexto}',
            ),
            isThreeLine: true,
            onTap: () => _editar(e),
            trailing: IconButton(
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _eliminar(e),
            ),
          ),
        );
      },
    );
  }
}
