import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

class FilePage extends StatefulWidget {
  const FilePage({super.key});

  @override
  State<FilePage> createState() => _FilePageState();
}

class _FilePageState extends State<FilePage> {
  Uint8List? _pdfBytes;

  @override
  void initState() {
    super.initState();
    _loadPdfFromAssets(); // 앱 시작 시 바로 로드
  }

  Future<void> _loadPdfFromAssets() async {
    final data = await rootBundle.load('assets/Lean.pdf');
    setState(() {
      _pdfBytes = data.buffer.asUint8List();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(0),
        child: Container(
          color: Colors.white,
            margin: EdgeInsets.all(0),
            padding: EdgeInsets.all(0),
            child: _pdfBytes == null
            ? const Center(child: CircularProgressIndicator()) // 로딩 중 표시
            : PdfPreview(
                build: (format) => _pdfBytes!,
              )
        ),
      ),
    );
  }
}
