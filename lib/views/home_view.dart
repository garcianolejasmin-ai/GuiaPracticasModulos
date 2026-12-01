import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/tramite_model.dart';
import '../services/tramite_storage.dart';
import 'menu_principal_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({Key? key}) : super(key: key);

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String? carreraSeleccionada;
  Map<String, DateTime> _fechasSeleccionadas = {};
  Timer? _avisoTimer;

  final List<Map<String, Object>> carreras = [
    {"nombre": "Desarrollo de Sistemas", "icono": Icons.computer},
    {"nombre": "Contabilidad", "icono": Icons.calculate},
    {"nombre": "Enfermería Técnica", "icono": Icons.medical_services},
    {"nombre": "Mecatrónica Automotriz", "icono": Icons.directions_car},
    {"nombre": "Tecnología Pesquera y Acuícola", "icono": Icons.set_meal},
    {
      "nombre": "Tecnología en Petróleo y Refinación",
      "icono": Icons.oil_barrel
    },
  ];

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
      setState(() => _fechasSeleccionadas = fechas);
      _programarAviso();
    } on PlatformException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudieron cargar las fechas: $error')),
        );
      }
    } on FormatException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudieron leer las fechas: $error')),
        );
      }
    }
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
    final fecha = fechasFuturas.first;
    final tiempoHastaAviso =
        DateTime(fecha.year, fecha.month, fecha.day).difference(ahora);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Cabecera institucional con degradado
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 60,
                bottom: 30,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(0),
                        ),
                        child: Image.asset(
                          'assets/logo_instituto.jpeg',
                          width: 52,
                          height: 52,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'IESTP "LUCIANO CASTILLO COLONNA"',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Text(
                              'Portal Oficial EFSRT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Gestiona tus Experiencias Formativas en Situaciones Reales de Trabajo paso a paso, con requisitos y tasas TUPA 2026.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (_tramitesConFechaAlcanzada.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¡Se alcanzó la fecha estimada de entrega!',
                      style: TextStyle(
                        color: Color(0xFF1B5E20),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    for (final tramite in _tramitesConFechaAlcanzada)
                      Text(
                        '${tramite.codigo} - ${tramite.titulo}: '
                        'consulta si el documento ya está disponible '
                        '(${formatearFecha(tramite.fechaEstimada(
                          _fechasSeleccionadas[tramite.codigo]!,
                          tramite.diasHabilesMaximos,
                        ))}).',
                        style: const TextStyle(color: Color(0xFF1B5E20)),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tarjeta de cuenta del Banco de la Nación
                  Card(
                    elevation: 2,
                    color: const Color(0xFFFFF8E1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Colors.amber.shade400),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: Colors.amber.shade700,
                            child: const Icon(
                              Icons.account_balance,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cuenta Banco de la Nación',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Colors.brown,
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'N° 00681002898',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                    color: Colors.black87,
                                  ),
                                ),
                                Text(
                                  'Válida para Carta de Presentación, Fichas y Constancias.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Selector de programa de estudio
                  const Text(
                    '1. Selecciona tu Programa de Estudios',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0D47A1),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.blue.shade200,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: carreraSeleccionada,
                        hint: const Text(
                          'Elige tu especialidad técnica...',
                        ),
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF0D47A1),
                        ),
                        items: carreras.map((item) {
                          final nombre = item["nombre"] as String;
                          final icono = item["icono"] as IconData;

                          return DropdownMenuItem<String>(
                            value: nombre,
                            child: Row(
                              children: [
                                Icon(
                                  icono,
                                  color: const Color(0xFF1976D2),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    nombre,
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (nuevoValor) {
                          setState(() {
                            carreraSeleccionada = nuevoValor;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Botón de ingreso
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0D47A1),
                        disabledBackgroundColor: Colors.grey.shade400,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 3,
                      ),
                      onPressed: carreraSeleccionada == null
                          ? null
                          : () async {
                              await Navigator.push<void>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MenuPrincipalView(
                                    carrera: carreraSeleccionada!,
                                  ),
                                ),
                              );
                              await _cargarFechasSeleccionadas();
                            },
                      icon: const Icon(
                        Icons.rocket_launch_rounded,
                        color: Colors.white,
                      ),
                      label: const Text(
                        'Iniciar Guía de Trámites',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Recordatorio de plazos
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.access_time_filled,
                          color: Color(0xFF0D47A1),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Ten en cuenta: Los trámites administrativos demoran entre 1 semana (5-10 días hábiles) hasta 15 días hábiles según el TUPA.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF0D47A1),
                            ),
                          ),
                        ),
                      ],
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
}
