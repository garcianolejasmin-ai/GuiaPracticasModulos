class TramiteTupa {
  final String codigo;
  final String titulo;
  final double costo;
  final String plazo;
  final String requisitos;
  final int diasHabilesMinimos;
  final int diasHabilesMaximos;

  const TramiteTupa({
    required this.codigo,
    required this.titulo,
    required this.costo,
    required this.plazo,
    required this.requisitos,
    required this.diasHabilesMinimos,
    required this.diasHabilesMaximos,
  });

  DateTime fechaEstimada(DateTime fechaInicio, int diasHabiles) {
    var fecha = DateTime(fechaInicio.year, fechaInicio.month, fechaInicio.day);
    var diasContados = 0;

    while (diasContados < diasHabiles) {
      if (fecha.weekday <= DateTime.friday) {
        diasContados++;
      }
      if (diasContados < diasHabiles) {
        fecha = fecha.add(const Duration(days: 1));
      }
    }

    return fecha;
  }
}

const List<TramiteTupa> tramitesTupa = [
  TramiteTupa(
    codigo: '11.5',
    titulo: 'Carta / Oficio de Presentación',
    costo: 27,
    plazo: '10 a 15 días hábiles',
    requisitos: 'Solicitud a Dirección + Recibo de pago',
    diasHabilesMinimos: 10,
    diasHabilesMaximos: 15,
  ),
  TramiteTupa(
    codigo: '11.4',
    titulo: 'Fichas de Evaluación EFSRT (3 por módulo)',
    costo: 63,
    plazo: '15 días hábiles',
    requisitos: '3 Fichas con firmas y sellos de empresa',
    diasHabilesMinimos: 15,
    diasHabilesMaximos: 15,
  ),
  TramiteTupa(
    codigo: '15.3',
    titulo: 'Hoja Resumen de Prácticas',
    costo: 21,
    plazo: '1 día hábil',
    requisitos: 'Recibo de pago (Egresado sistema modular)',
    diasHabilesMinimos: 1,
    diasHabilesMaximos: 1,
  ),
  TramiteTupa(
    codigo: '9.9',
    titulo: 'Constancia de Prácticas Preprofesionales',
    costo: 45,
    plazo: '10 días hábiles',
    requisitos: 'Solicitud al director + Recibo de pago',
    diasHabilesMinimos: 10,
    diasHabilesMaximos: 10,
  ),
  TramiteTupa(
    codigo: '11.6',
    titulo: 'Certificación Modular',
    costo: 89,
    plazo: '15 días hábiles',
    requisitos: 'Solicitud + 02 Fotos + Recibo de pago',
    diasHabilesMinimos: 15,
    diasHabilesMaximos: 15,
  ),
];

String formatearFecha(DateTime fecha) {
  final dia = fecha.day.toString().padLeft(2, '0');
  final mes = fecha.month.toString().padLeft(2, '0');
  return '$dia/$mes/${fecha.year}';
}
