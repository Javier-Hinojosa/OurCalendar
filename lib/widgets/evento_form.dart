import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/evento.dart';
import '../theme/app_theme.dart';
import '../utils/formato_hora.dart';
import 'calendario_header.dart' show capitalizar;

/// Hoja inferior para crear o editar un evento. Devuelve el [Evento] o null.
Future<Evento?> mostrarFormularioEvento(
  BuildContext context, {
  required DateTime dia,
  Evento? existente,
}) {
  return showModalBottomSheet<Evento>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => EventoForm(dia: dia, existente: existente),
  );
}

class EventoForm extends StatefulWidget {
  const EventoForm({super.key, required this.dia, this.existente});

  final DateTime dia;
  final Evento? existente;

  @override
  State<EventoForm> createState() => _EventoFormState();
}

class _EventoFormState extends State<EventoForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombre;
  late final TextEditingController _lugar;
  late final TextEditingController _detalle;
  late Vestimenta _vestimenta;
  late DateTime _fecha;
  late TimeOfDay _hora;
  String? _errorFecha;

  bool get _editando => widget.existente != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existente;
    _nombre = TextEditingController(text: e?.nombre);
    _lugar = TextEditingController(text: e?.lugar);
    _detalle = TextEditingController(text: e?.vestimentaDetalle);
    _vestimenta = e?.vestimenta ?? Vestimenta.informal;
    // Un evento nuevo nunca arranca en un día pasado: se usa hoy.
    final base =
        e?.fecha ??
        (Evento.esFechaPasada(widget.dia) ? Evento.hoy() : widget.dia);
    _fecha = DateTime(base.year, base.month, base.day);
    if (Evento.esFechaPasada(_fecha)) {
      _errorFecha = 'Este evento ya pasó. Elige hoy o una fecha posterior.';
    }
    _hora = e != null
        ? TimeOfDay.fromDateTime(e.fecha)
        : const TimeOfDay(hour: 9, minute: 0);
  }

  @override
  void dispose() {
    _nombre.dispose();
    _lugar.dispose();
    _detalle.dispose();
    super.dispose();
  }

  Future<void> _elegirFecha() async {
    final hoy = Evento.hoy();
    final f = await showDatePicker(
      context: context,
      // Los días anteriores a hoy aparecen deshabilitados.
      initialDate: _fecha.isBefore(hoy) ? hoy : _fecha,
      firstDate: hoy,
      lastDate: DateTime(2100),
    );
    if (f != null) {
      setState(() {
        _fecha = f;
        _errorFecha = null;
      });
    }
  }

  Future<void> _elegirHora() async {
    final h = await elegirHora12(context, _hora);
    if (h != null) setState(() => _hora = h);
  }

  void _guardar() {
    final camposOk = _formKey.currentState!.validate();
    if (Evento.esFechaPasada(_fecha)) {
      setState(
        () => _errorFecha = 'No se pueden guardar fechas anteriores a hoy.',
      );
      return;
    }
    if (!camposOk) return;
    Navigator.of(context).pop(
      Evento(
        id: widget.existente?.id,
        nombre: _nombre.text,
        lugar: _lugar.text,
        vestimenta: _vestimenta,
        vestimentaDetalle: _vestimenta == Vestimenta.otro
            ? _detalle.text
            : null,
        fecha: DateTime(
          _fecha.year,
          _fecha.month,
          _fecha.day,
          _hora.hour,
          _hora.minute,
        ),
      ),
    );
  }

  String? _requerido(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Campo obligatorio' : null;

  @override
  Widget build(BuildContext context) {
    final fechaTexto = capitalizar(DateFormat.MMMEd('es').format(_fecha));

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Calendario',
                style: TextStyle(
                  color: AppColors.coral,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _editando ? 'Editar evento' : 'Nuevo evento',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: AppColors.texto,
                ),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _nombre,
                autofocus: !_editando,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Nombre del evento',
                  prefixIcon: Icon(Icons.event),
                ),
                validator: _requerido,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _lugar,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Lugar',
                  prefixIcon: Icon(Icons.place),
                ),
                validator: _requerido,
              ),
              const SizedBox(height: 16),
              const Text(
                '¿CÓMO IR VESTIDO?',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppColors.coralOscuro,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<Vestimenta>(
                segments: [
                  for (final v in Vestimenta.values)
                    ButtonSegment(
                      value: v,
                      label: Text(v.etiqueta),
                      icon: Icon(v.icono),
                    ),
                ],
                selected: {_vestimenta},
                onSelectionChanged: (s) =>
                    setState(() => _vestimenta = s.first),
              ),
              if (_vestimenta == Vestimenta.otro) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _detalle,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Especifica la vestimenta',
                    hintText: 'Ej. deportiva, temática, de gala…',
                    prefixIcon: Icon(Icons.edit_note),
                  ),
                  validator: _requerido,
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _elegirFecha,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(fechaTexto, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: _elegirHora,
                    icon: const Icon(Icons.schedule),
                    label: Text(formatoHoraDelDia(_hora)),
                  ),
                ],
              ),
              if (_errorFecha != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8, left: 12),
                  child: Text(
                    _errorFecha!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _guardar,
                icon: const Icon(Icons.save),
                label: Text(_editando ? 'Guardar cambios' : 'Crear evento'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
