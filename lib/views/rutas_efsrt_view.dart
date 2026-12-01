import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/tramite_model.dart';
import '../services/tramite_storage.dart';

class RutasEfsrtView extends StatefulWidget {
  final String carrera;
  final ValueChanged<String> onViewPdf;
  final ValueChanged<Map<String, DateTime>> onSelectionChanged;

  const RutasEfsrtView({
    Key? key,
    required this.carrera,
    required this.onViewPdf,
    required this.onSelectionChanged,
  }) : super(key: key);

  @override
  State<RutasEfsrtView> createState() => _RutasEfsrtViewState();
}

class _RutasEfsrtViewState extends State<RutasEfsrtView> {
  final Map<String, DateTime> _fechasSeleccionadas = {};
  bool _cargandoFechas = true;
  bool _guardandoFecha = false;
  Timer? _avisoTimer;

  @override
  void initState() {
    super.initState();
    _cargarFechasSeleccionadas();
  }

  @override
  void dispose() {
    _avisoTimer?.cancel();
    super.dispose();
  }

  Future<void> _cargarFechasSeleccionadas() async {
    try {
      final fechas = await TramiteStorage.cargarFechas();
      if (!mounted) return;
      setState(() {
        _fechasSeleccionadas.addAll(fechas);
        _cargandoFechas = false;
      });
      _notificarSelecciones();
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _cargandoFechas = false);
      _mostrarError('No se pudieron cargar los trámites guardados: $error');
    } on FormatException catch (error) {
      if (!mounted) return;
      setState(() => _cargandoFechas = false);
      _mostrarError('No se pudieron leer las fechas guardadas: $error');
    }
  }

  Future<void> _cambiarSeleccion(
    TramiteTupa tramite,
    bool seleccionado,
  ) async {
    if (_cargandoFechas || _guardandoFecha) return;

    final ahora = DateTime.now();
    final fecha =
        seleccionado ? DateTime(ahora.year, ahora.month, ahora.day) : null;
    setState(() => _guardandoFecha = true);

    try {
      final guardado = await TramiteStorage.guardarFecha(tramite.codigo, fecha);
      if (!mounted) return;
      if (!guardado) {
        setState(() => _guardandoFecha = false);
        _mostrarError('No se pudo guardar la selección del trámite.');
        return;
      }

      setState(() {
        if (fecha == null) {
          _fechasSeleccionadas.remove(tramite.codigo);
        } else {
          _fechasSeleccionadas[tramite.codigo] = fecha;
        }
        _guardandoFecha = false;
      });
      _notificarSelecciones();
      if (seleccionado) _verificarSeleccionCompleta();
    } on PlatformException catch (error) {
      if (!mounted) return;
      setState(() => _guardandoFecha = false);
      _mostrarError('No se pudo guardar la selección del trámite: $error');
    }
  }

  void _notificarSelecciones() {
    widget.onSelectionChanged(Map.unmodifiable(_fechasSeleccionadas));
    _programarAviso();
  }

  void _programarAviso() {
    _avisoTimer?.cancel();
    final ahora = DateTime.now();
    final inicioDeHoy = DateTime(ahora.year, ahora.month, ahora.day);
    final fechasFuturas = tramitesTupa
        .where((tramite) => _fechasSeleccionadas.containsKey(tramite.codigo))
        .map(
          (tramite) => tramite.fechaEstimada(
            _fechasSeleccionadas[tramite.codigo]!,
            tramite.diasHabilesMaximos,
          ),
        )
        .where((fecha) => fecha.isAfter(inicioDeHoy))
        .toList()
      ..sort();

    if (fechasFuturas.isEmpty) return;
    final proximaFecha = fechasFuturas.first;
    final tiempoHastaAviso = DateTime(
      proximaFecha.year,
      proximaFecha.month,
      proximaFecha.day,
    ).difference(ahora);
    _avisoTimer = Timer(tiempoHastaAviso, () {
      if (!mounted) return;
      setState(() {});
      _programarAviso();
    });
  }

  List<TramiteTupa> get _tramitesConFechaAlcanzada {
    final ahora = DateTime.now();
    final inicioDeHoy = DateTime(ahora.year, ahora.month, ahora.day);
    return tramitesTupa.where((tramite) {
      final fechaInicio = _fechasSeleccionadas[tramite.codigo];
      return fechaInicio != null &&
          !tramite
              .fechaEstimada(fechaInicio, tramite.diasHabilesMaximos)
              .isAfter(inicioDeHoy);
    }).toList();
  }

  void _verificarSeleccionCompleta() {
    if (tramitesTupa.every(
      (tramite) => _fechasSeleccionadas.containsKey(tramite.codigo),
    )) {
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('🎉 ¡Todos los trámites seleccionados!'),
          content: const Text(
            'Puedes consultar sus fechas estimadas en la pestaña Calendario.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Aceptar'),
            ),
          ],
        ),
      );
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  void _mostrarMasInformacion(TramiteTupa tramite) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${tramite.codigo} - ${tramite.titulo}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Requisitos',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(tramite.requisitos),
            const SizedBox(height: 12),
            const Text(
              'Plazo estimado',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(tramite.plazo),
            const SizedBox(height: 12),
            const Text(
              'Costo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('S/ ${tramite.costo.toStringAsFixed(2)}'),
            const SizedBox(height: 12),
            const Text(
              'Marca el trámite para calcular su fecha aproximada y '
              'agregarlo al calendario.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  String _textoFechaEstimada(TramiteTupa tramite, DateTime inicio) {
    final fechaMinima = tramite.fechaEstimada(
      inicio,
      tramite.diasHabilesMinimos,
    );
    final fechaMaxima = tramite.fechaEstimada(
      inicio,
      tramite.diasHabilesMaximos,
    );
    if (fechaMinima == fechaMaxima) {
      return 'Entrega aproximada: ${formatearFecha(fechaMaxima)}';
    }
    return 'Entrega aproximada: ${formatearFecha(fechaMinima)} al '
        '${formatearFecha(fechaMaxima)}';
  }

  @override
  Widget build(BuildContext context) {
    final costoTotalSeleccionado = tramitesTupa
        .where((tramite) => _fechasSeleccionadas.containsKey(tramite.codigo))
        .fold<double>(0, (suma, tramite) => suma + tramite.costo);
    final tramitesListos = _tramitesConFechaAlcanzada;

    return Scaffold(
      appBar: AppBar(
        title: Text('EFSRT: ${widget.carrera}'),
        backgroundColor: const Color.fromARGB(255, 81, 144, 239),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            color: const Color.fromARGB(255, 246, 251, 255),
            child: const Row(
              children: [
                Icon(Icons.payment, color: Color.fromARGB(255, 202, 137, 114)),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Banco de la Nación - Cuenta: 00681002898\n'
                    '(Aplica para Carta, Fichas y Constancias)',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          if (_cargandoFechas) const LinearProgressIndicator(),
          if (tramitesListos.isNotEmpty)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.green.shade300),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '¡Se alcanzó la fecha estimada!',
                    style: TextStyle(
                      color: Color(0xFF1B5E20),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  for (final tramite in tramitesListos)
                    Text(
                      '${tramite.codigo} - ${tramite.titulo}: '
                      'consulta si el documento ya está disponible.',
                      style: const TextStyle(color: Color(0xFF1B5E20)),
                    ),
                ],
              ),
            ),
          Expanded(
            child: ListView.builder(
              itemCount: tramitesTupa.length,
              itemBuilder: (context, index) {
                final tramite = tramitesTupa[index];
                final fechaSeleccionada = _fechasSeleccionadas[tramite.codigo];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 12, 8, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${tramite.codigo} - ${tramite.titulo}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Requisitos: ${tramite.requisitos}\n'
                                      '⏱️ Plazo: ${tramite.plazo}\n'
                                      '💰 Costo: S/ ${tramite.costo.toStringAsFixed(2)}'
                                      '${fechaSeleccionada == null ? '' : '\n${_textoFechaEstimada(tramite, fechaSeleccionada)}'}',
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Checkbox(
                              value: fechaSeleccionada != null,
                              onChanged: _cargandoFechas || _guardandoFecha
                                  ? null
                                  : (valor) => _cambiarSeleccion(
                                        tramite,
                                        valor ?? false,
                                      ),
                            ),
                          ],
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Wrap(
                            spacing: 4,
                            children: [
                              TextButton.icon(
                                onPressed: () =>
                                    widget.onViewPdf(tramite.codigo),
                                icon: const Icon(
                                  Icons.picture_as_pdf_outlined,
                                  size: 18,
                                ),
                                label: const Text('Ver PDF'),
                              ),
                              TextButton.icon(
                                onPressed: () =>
                                    _mostrarMasInformacion(tramite),
                                icon: const Icon(Icons.info_outline, size: 18),
                                label: const Text('Ver más'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Trámites Seleccionados:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Text(
                  'S/ ${costoTotalSeleccionado.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Color.fromARGB(255, 4, 3, 0),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
