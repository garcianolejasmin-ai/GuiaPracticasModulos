import 'package:shared_preferences/shared_preferences.dart';

import '../models/tramite_model.dart';

class TramiteStorage {
  static const String _prefijo = 'fecha_solicitud_tramite_';

  static Future<Map<String, DateTime>> cargarFechas() async {
    final preferencias = await SharedPreferences.getInstance();
    final fechas = <String, DateTime>{};

    for (final tramite in tramitesTupa) {
      final valor = preferencias.getString('$_prefijo${tramite.codigo}');
      if (valor == null) continue;

      final fecha = DateTime.tryParse(valor);
      if (fecha == null) {
        throw FormatException(
          'La fecha guardada para el trámite ${tramite.codigo} no es válida.',
        );
      }
      fechas[tramite.codigo] = DateTime(fecha.year, fecha.month, fecha.day);
    }

    return fechas;
  }

  static Future<bool> guardarFecha(String codigo, DateTime? fecha) async {
    final preferencias = await SharedPreferences.getInstance();
    final clave = '$_prefijo$codigo';

    if (fecha == null) {
      return preferencias.remove(clave);
    }

    final fechaNormalizada = DateTime(fecha.year, fecha.month, fecha.day);
    return preferencias.setString(clave, fechaNormalizada.toIso8601String());
  }
}
