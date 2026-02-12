import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

class PdfViewerPage extends StatefulWidget {
  final dynamic pdfFile; // PdfFile 모델

  const PdfViewerPage({super.key, required this.pdfFile});

  @override
  State<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends State<PdfViewerPage> {
  dynamic _pdfBytes;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    // 가짜: asset 경로 사용. 실제로는 pdfFile.assetPath 또는 API
    final path = widget.pdfFile.assetPath ?? 'assets/Lean.pdf';
    try {
      final data = await rootBundle.load(path);
      setState(() {
        _pdfBytes = data.buffer.asUint8List();
      });
    } catch (_) {
      // asset 없으면 기본 PDF
      final data = await rootBundle.load('assets/Lean.pdf');
      setState(() {
        _pdfBytes = data.buffer.asUint8List();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pdfFile.name ?? 'PDF'),
      ),
      body: _pdfBytes == null
          ? const Center(child: CircularProgressIndicator())
          : PdfPreview(build: (format) => Future.value(_pdfBytes)),
    );
  }
}
