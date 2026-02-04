import 'dart:typed_data'; // Uint8List 사용을 위해 필요
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class PdfWebPlayer extends StatelessWidget {
  final String title;
  final Uint8List? fileBytes; // 파일 데이터
  final String? url;          // 혹은 웹 주소

  const PdfWebPlayer({super.key, required this.title, this.fileBytes, this.url});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: fileBytes != null
          ? SfPdfViewer.memory(fileBytes!) // 메모리에서 바로 읽기
          : url != null
          ? SfPdfViewer.network(url!)   // 온라인 주소에서 읽기
          : const Center(child: Text("파일을 불러올 수 없습니다.")),
    );
  }
}
