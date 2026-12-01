import 'package:flutter/material.dart';

import '../models/tramite_model.dart';

class CalendarioView extends StatefulWidget {
  final Map<String, DateTime> selecciones;

  const CalendarioView({Key? key, required this.selecciones}) : super(key: key);

  @override
  State<CalendarioView> createState() => _CalendarioViewState();
}

class _CalendarioViewState extends State<CalendarioView> {
  static const List<Color> _colores = [
    Color(0xFF0D47A1),
    Color(0xFF00897B),
    Color(0xFFEF6C00),
    Color(0xFF8E24AA),
    Color(0xFF546E7A),
  ];

  static const List<String> _diasSemana = [
    'Lun',
    'Mar',
    'Mié',
    'Jue',
    'Vie',
    'Sáb',
    'Dom',
  ];

  late DateTime _mesActual;

  @override
  void initState() {
    super.initState();
    final ahora = DateTime.now();
    _mesActual = DateTime(ahora.year, ahora.month);
  }

  List<TramiteTupa> get _tramitesSeleccionados => tramitesTupa
      .where((tramite) => widget.selecciones.containsKey(tramite.codigo))
      .toList();

  DateTime _fechaMinima(TramiteTupa tramite) => tramite.fechaEstimada(
        widget.selecciones[tramite.codigo]!,
        tramite.diasHabilesMinimos,
      );

  DateTime _fechaMaxima(TramiteTupa tramite) => tramite.fechaEstimada(
        widget.selecciones[tramite.codigo]!,
        tramite.diasHabilesMaximos,
      );

  bool _mismaFecha(DateTime primera, DateTime segunda) =>
      primera.year == segunda.year &&
      primera.month == segunda.month &&
      primera.day == segunda.day;

  Color _colorTramite(TramiteTupa tramite) {
    final indice = tramitesTupa.indexOf(tramite);
    return _colores[indice % _colores.length];
  }

  Widget _crearDia(DateTime fecha, int mes) {
    final dentroDelMes = fecha.month == mes;
    final inicios = _tramitesSeleccionados
        .where(
          (tramite) => _mismaFecha(widget.selecciones[tramite.codigo]!, fecha),
        )
        .toList();
    final rangos = _tramitesSeleccionados.where((tramite) {
      return fecha.weekday <= DateTime.friday &&
          !fecha.isBefore(_fechaMinima(tramite)) &&
          !fecha.isAfter(_fechaMaxima(tramite));
    }).toList();
    final marcadores = <TramiteTupa>{...inicios, ...rangos}.toList();
    final esHoy = _mismaFecha(fecha, DateTime.now());
    final esInicio = inicios.isNotEmpty;
    final esRango = rangos.isNotEmpty;
    final nombres = marcadores
        .map((tramite) => '${tramite.codigo} - ${tramite.titulo}')
        .join('\n');

    return Tooltip(
      message: nombres.isEmpty ? formatearFecha(fecha) : nombres,
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: esInicio
              ? const Color(0xFF0D47A1)
              : esRango
                  ? const Color(0xFFE3F2FD)
                  : null,
          borderRadius: BorderRadius.circular(10),
          border: esHoy
              ? Border.all(color: const Color(0xFF1976D2), width: 1.5)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${fecha.day}',
              style: TextStyle(
                color: esInicio
                    ? Colors.white
                    : dentroDelMes
                        ? Colors.black87
                        : Colors.grey,
                fontSize: 12,
                fontWeight: esInicio || esHoy ? FontWeight.bold : null,
              ),
            ),
            const SizedBox(height: 2),
            SizedBox(
              height: 5,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final tramite in marcadores.take(4))
                    Container(
                      width: 3,
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: esInicio && inicios.contains(tramite)
                            ? Colors.white
                            : _colorTramite(tramite),
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primerDia = DateTime(_mesActual.year, _mesActual.month, 1);
    final desplazamiento = primerDia.weekday - DateTime.monday;
    final inicioCuadricula = primerDia.subtract(Duration(days: desplazamiento));
    final diasDelMes = DateTime(_mesActual.year, _mesActual.month + 1, 0).day;
    final cantidadDeDias = ((desplazamiento + diasDelMes + 6) ~/ 7) * 7;
    final tituloMes = '${_nombreMes(_mesActual.month)} ${_mesActual.year}';
    final tramites = _tramitesSeleccionados;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario de trámites'),
        backgroundColor: const Color(0xFF0D47A1),
      ),
      body: tramites.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Marca un trámite en Ruta EFSRT para ver aquí la fecha de '
                  'selección y su rango estimado de entrega.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(2, 2, 2, 6),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'Mes anterior',
                                onPressed: () => setState(() {
                                  _mesActual = DateTime(
                                    _mesActual.year,
                                    _mesActual.month - 1,
                                  );
                                }),
                                icon: const Icon(Icons.chevron_left),
                              ),
                              Expanded(
                                child: Text(
                                  tituloMes,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Mes siguiente',
                                onPressed: () => setState(() {
                                  _mesActual = DateTime(
                                    _mesActual.year,
                                    _mesActual.month + 1,
                                  );
                                }),
                                icon: const Icon(Icons.chevron_right),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              for (final dia in _diasSemana)
                                Expanded(
                                  child: Center(
                                    child: Text(
                                      dia,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black54,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          GridView.count(
                            crossAxisCount: 7,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: 1.7,
                            children: List.generate(cantidadDeDias, (indice) {
                              final fecha =
                                  inicioCuadricula.add(Duration(days: indice));
                              return _crearDia(fecha, _mesActual.month);
                            }),
                          ),
                          const SizedBox(height: 8),
                          const Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            alignment: WrapAlignment.center,
                            children: [
                              _LeyendaCalendario(
                                color: Color(0xFF0D47A1),
                                texto: 'Día de selección',
                              ),
                              _LeyendaCalendario(
                                color: Color(0xFFE3F2FD),
                                texto: 'Rango estimado de entrega',
                                borde: Color(0xFF90CAF9),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Trámites seleccionados',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final tramite in tramites) _crearResumenTramite(tramite),
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Las fechas son aproximadas. El cálculo excluye sábados '
                      'y domingos, pero no considera feriados.',
                      style: TextStyle(color: Colors.black54, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _crearResumenTramite(TramiteTupa tramite) {
    final inicio = widget.selecciones[tramite.codigo]!;
    final fechaMinima = _fechaMinima(tramite);
    final fechaMaxima = _fechaMaxima(tramite);
    final plazo = fechaMinima == fechaMaxima
        ? formatearFecha(fechaMaxima)
        : '${formatearFecha(fechaMinima)} al ${formatearFecha(fechaMaxima)}';
    final hoy = DateTime.now();
    final fechaMaximaDia = DateTime(
      fechaMaxima.year,
      fechaMaxima.month,
      fechaMaxima.day,
    );
    final hoyDia = DateTime(hoy.year, hoy.month, hoy.day);
    final color = _colorTramite(tramite);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          radius: 8,
        ),
        title: Text('${tramite.codigo} - ${tramite.titulo}'),
        subtitle: Text(
          'Seleccionado: ${formatearFecha(inicio)}\n'
          'Entrega aproximada: $plazo\n'
          '${!fechaMaximaDia.isAfter(hoyDia) ? 'Se alcanzó la fecha estimada.' : tramite.plazo}',
        ),
      ),
    );
  }

  String _nombreMes(int mes) {
    const nombres = [
      'Enero',
      'Febrero',
      'Marzo',
      'Abril',
      'Mayo',
      'Junio',
      'Julio',
      'Agosto',
      'Septiembre',
      'Octubre',
      'Noviembre',
      'Diciembre',
    ];
    return nombres[mes - 1];
  }
}

class _LeyendaCalendario extends StatelessWidget {
  final Color color;
  final String texto;
  final Color? borde;

  const _LeyendaCalendario({
    required this.color,
    required this.texto,
    this.borde,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: borde == null ? null : Border.all(color: borde!),
          ),
        ),
        const SizedBox(width: 6),
        Text(texto, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
