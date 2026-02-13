import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:out_ai_dea/models/app_models.dart';
import 'package:out_ai_dea/providers/auth_provider.dart';
import 'package:printing/printing.dart';

class PdfViewerPage extends ConsumerStatefulWidget {
  final PdfFile pdfFile;

  const PdfViewerPage({super.key, required this.pdfFile});

  @override
  ConsumerState<PdfViewerPage> createState() => _PdfViewerPageState();
}

class _PdfViewerPageState extends ConsumerState<PdfViewerPage> {
  Uint8List? _pdfBytes;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    try {
      final bytes = await ref
          .read(apiClientProvider)
          .downloadMaterialFile(
            courseId: widget.pdfFile.subjectId,
            materialId: widget.pdfFile.id,
          );
      if (!mounted) return;
      setState(() {
        _pdfBytes = bytes;
        _error = null;
      });
    } catch (e) {
      final data = await rootBundle.load(widget.pdfFile.assetPath);
      if (!mounted) return;
      setState(() {
        _pdfBytes = data.buffer.asUint8List();
        _error = 'PDF API 로드 실패, 샘플 파일로 대체됨: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.pdfFile.name)),
      body: Column(
        children: [
          if (_error != null)
            MaterialBanner(
              content: Text(_error!),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _error = null),
                  child: const Text('닫기'),
                ),
              ],
            ),
          Expanded(
            child: _pdfBytes == null
                ? const Center(child: CircularProgressIndicator())
                : PdfPreview(build: (format) => Future.value(_pdfBytes!)),
          ),
        ],
      ),
    );
  }
}
