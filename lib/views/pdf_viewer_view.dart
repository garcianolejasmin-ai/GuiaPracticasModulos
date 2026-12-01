import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

class PdfViewerView extends StatelessWidget {
  final String titulo;
  final String archivo;

  const PdfViewerView({
    Key? key,
    required this.titulo,
    required this.archivo,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(titulo),
        backgroundColor: const Color(0xFF0D47A1),
      ),
      body: PdfViewer.asset(
        archivo,
        params: const PdfViewerParams(
          backgroundColor: Color(0xFFE6EAF0),
        ),
      ),
    );
  }
}
