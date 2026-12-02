import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/nota_data.dart';
import '../widgets/nota_sheet.dart';

class NotaPreviewScreen extends StatefulWidget {
  final NotaData data;

  const NotaPreviewScreen({super.key, required this.data});

  @override
  State<NotaPreviewScreen> createState() => _NotaPreviewScreenState();
}

class _NotaPreviewScreenState extends State<NotaPreviewScreen> {
  final GlobalKey _boundaryKey = GlobalKey();
  final DateTime _printedAt = DateTime.now();
  bool _busy = false;

  Future<Uint8List?> _capturePng() async {
    final boundary = _boundaryKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final image = await boundary.toImage(pixelRatio: 3);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes?.buffer.asUint8List();
  }

  Future<void> _printOrSave() async {
    setState(() => _busy = true);
    try {
      final png = await _capturePng();
      if (png == null) return;

      final doc = pw.Document();
      final img = pw.MemoryImage(png);
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          margin: pw.EdgeInsets.zero,
          build: (_) => pw.Align(
            alignment: pw.Alignment.topCenter,
            child: pw.Image(img, fit: pw.BoxFit.fitWidth),
          ),
        ),
      );

      await Printing.layoutPdf(
        onLayout: (_) async => doc.save(),
        name: '${widget.data.invoiceNumber.replaceAll('/', '-')}.pdf',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pratinjau Nota')),
      backgroundColor: const Color(0xFFE9EDF2),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: FittedBox(
                    fit: BoxFit.fitWidth,
                    child: RepaintBoundary(
                      key: _boundaryKey,
                      child: NotaSheet(
                        data: widget.data,
                        printedAt: _printedAt,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Ubah Data'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _printOrSave,
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('Cetak / Simpan PDF'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
