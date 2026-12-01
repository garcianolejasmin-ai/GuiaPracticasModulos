import 'package:flutter/material.dart';

import 'pdf_viewer_view.dart';

class _DocumentoPdf {
  final String titulo;
  final String descripcion;
  final String archivo;
  final String identificador;
  final Set<String> codigosTramite;

  const _DocumentoPdf({
    required this.titulo,
    required this.descripcion,
    required this.archivo,
    required this.identificador,
    this.codigosTramite = const {},
  });
}

class FormatosView extends StatefulWidget {
  final String? codigoSeleccionado;

  const FormatosView({Key? key, this.codigoSeleccionado}) : super(key: key);

  @override
  State<FormatosView> createState() => _FormatosViewState();
}

class _FormatosViewState extends State<FormatosView> {
  static const List<_DocumentoPdf> _documentos = [
    _DocumentoPdf(
      titulo: 'TUPA 2026 - PDF oficial',
      descripcion: 'Tarifario y procedimientos institucionales 2026.',
      archivo: 'assets/documentos/tupa_2026.pdf',
      identificador: 'tupa-2026',
      codigosTramite: {'9.9', '15.3'},
    ),
    _DocumentoPdf(
      titulo: 'Solicitud de cartas EFSRT',
      descripcion: 'Formato institucional para solicitar cartas EFSRT.',
      archivo: 'assets/documentos/solicitud_cartas_efsrt.pdf',
      identificador: 'solicitud-cartas',
      codigosTramite: {'11.5'},
    ),
    _DocumentoPdf(
      titulo: 'Formato de control semanal EFSRT',
      descripcion: 'Formato de seguimiento y control semanal de EFSRT.',
      archivo: 'assets/documentos/formato_control_semanal_efsrt.pdf',
      identificador: 'control-semanal',
      codigosTramite: {'11.4'},
    ),
    _DocumentoPdf(
      titulo: 'Modelo de constancia - Módulo I',
      descripcion: 'Documento de referencia del Módulo I.',
      archivo: 'assets/documentos/modelo_constancia_modulo_i.pdf',
      identificador: 'constancia-modulo-i',
      codigosTramite: {'11.6'},
    ),
    _DocumentoPdf(
      titulo: 'Modelo de constancia - Módulo II',
      descripcion: 'Documento de referencia del Módulo II.',
      archivo: 'assets/documentos/modelo_constancia_modulo_ii.pdf',
      identificador: 'constancia-modulo-ii',
      codigosTramite: {'11.6'},
    ),
    _DocumentoPdf(
      titulo: 'Modelo de constancia - Módulo III',
      descripcion: 'Documento de referencia del Módulo III.',
      archivo: 'assets/documentos/modelo_constancia_modulo_iii.pdf',
      identificador: 'constancia-modulo-iii',
      codigosTramite: {'11.6'},
    ),
  ];

  late final List<GlobalKey> _documentKeys =
      List.generate(_documentos.length, (_) => GlobalKey());

  @override
  void initState() {
    super.initState();
    _scrollToSelectedDocument();
  }

  @override
  void didUpdateWidget(covariant FormatosView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.codigoSeleccionado != widget.codigoSeleccionado) {
      _scrollToSelectedDocument();
    }
  }

  int? get _indiceDocumentoSeleccionado {
    final codigo = widget.codigoSeleccionado;
    if (codigo == null) return null;
    final indice = _documentos.indexWhere(
      (documento) => documento.codigosTramite.contains(codigo),
    );
    return indice == -1 ? null : indice;
  }

  void _scrollToSelectedDocument() {
    final indice = _indiceDocumentoSeleccionado;
    if (indice == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final itemContext = _documentKeys[indice].currentContext;
      if (itemContext == null) return;
      Scrollable.ensureVisible(
        itemContext,
        duration: const Duration(milliseconds: 350),
        alignment: 0.15,
        curve: Curves.easeInOut,
      );
    });
  }

  void _abrirPdf(_DocumentoPdf documento) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PdfViewerView(
          titulo: documento.titulo,
          archivo: documento.archivo,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formatos y Guías'),
        backgroundColor: const Color(0xFF0D47A1),
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          for (var indice = 0; indice < _documentos.length; indice++)
            Builder(builder: (context) {
              final documento = _documentos[indice];
              final seleccionado = indice == _indiceDocumentoSeleccionado;
              return Card(
                key: _documentKeys[indice],
                color: seleccionado ? const Color(0xFFE3F2FD) : null,
                elevation: seleccionado ? 5 : 2,
                margin: const EdgeInsets.symmetric(vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: seleccionado
                      ? const BorderSide(color: Color(0xFF0D47A1), width: 2)
                      : BorderSide.none,
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: seleccionado
                        ? const Color(0xFF0D47A1)
                        : Colors.redAccent,
                    child:
                        const Icon(Icons.picture_as_pdf, color: Colors.white),
                  ),
                  title: Text(
                    documento.titulo,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: seleccionado ? const Color(0xFF0D47A1) : null,
                    ),
                  ),
                  subtitle: Text(
                    seleccionado
                        ? '${documento.descripcion}\n'
                            'Trámite seleccionado: TUPA '
                            '${widget.codigoSeleccionado}'
                        : documento.descripcion,
                  ),
                  isThreeLine: seleccionado,
                  trailing: ElevatedButton.icon(
                    key: ValueKey('abrir-pdf-${documento.identificador}'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D47A1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () => _abrirPdf(documento),
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text(
                      'Ver PDF',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              );
            }),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'Los documentos Word originales se convirtieron a PDF para '
              'poder consultarlos desde la aplicación.',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
