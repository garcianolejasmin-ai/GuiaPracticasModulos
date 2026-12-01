import 'package:flutter/material.dart';

import 'rutas_efsrt_view.dart';
import 'formatos_view.dart';
import 'oficinas_view.dart';
import 'calendario_view.dart';

class MenuPrincipalView extends StatefulWidget {
  final String carrera;
  const MenuPrincipalView({Key? key, required this.carrera}) : super(key: key);

  @override
  State<MenuPrincipalView> createState() => _MenuPrincipalViewState();
}

class _MenuPrincipalViewState extends State<MenuPrincipalView> {
  int _indiceActual = 0;
  String? _codigoFormatoSeleccionado;
  Map<String, DateTime> _fechasSeleccionadas = {};

  void _abrirFormato(String codigo) {
    setState(() {
      _codigoFormatoSeleccionado = codigo;
      _indiceActual = 1;
    });
  }

  void _actualizarFechas(Map<String, DateTime> fechas) {
    setState(() {
      _fechasSeleccionadas = fechas;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _indiceActual,
        children: [
          RutasEfsrtView(
            carrera: widget.carrera,
            onViewPdf: _abrirFormato,
            onSelectionChanged: _actualizarFechas,
          ),
          FormatosView(codigoSeleccionado: _codigoFormatoSeleccionado),
          CalendarioView(selecciones: _fechasSeleccionadas),
          const OficinasView(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceActual,
        selectedItemColor: const Color(0xFF0D47A1),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _indiceActual = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist),
            label: 'Ruta EFSRT',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.download_rounded),
            label: 'Formatos y Guías',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Calendario',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.business_rounded),
            label: 'Oficinas',
          ),
        ],
      ),
    );
  }
}
