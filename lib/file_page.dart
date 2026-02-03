import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class FilePage extends StatefulWidget {
  const FilePage({super.key});

  @override
  State<FilePage> createState() => _FilePageState();
}

class _FilePageState extends State<FilePage> {
  List<PlatformFile> _selectedFiles = [];


  Future<void> _pickFiles() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      // type: FileType.custom,       <-- 이 부분을
      // allowedExtensions: ['pdf'],  <-- 주석 처리하고 아래로 변경
      type: FileType.any,
    );

    if (result != null) {
      setState(() {
        _selectedFiles.addAll(result.files);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("파일 업로드", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("업로드할 파일을 선택하세요", style: TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 20),

            // 점선 박스 느낌의 업로드 버튼
            InkWell(
              onTap: _pickFiles,
              child: Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.3), style: BorderStyle.values[0]), // 실제 구현시 dash 패키지 사용 권장
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.cloud_upload_outlined, size: 40, color: Colors.blue),
                    SizedBox(height: 10),
                    Text("파일 찾아보기", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),
            const Text("선택된 파일", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),

            // 선택된 파일 리스트
            Expanded(
              child: _selectedFiles.isEmpty
                  ? const Center(child: Text("선택된 파일이 없습니다."))
                  : ListView.builder(
                itemCount: _selectedFiles.length,
                itemBuilder: (context, index) {
                  final file = _selectedFiles[index];
                  return ListTile(
                    leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                    title: Text(file.name),
                    subtitle: Text("${(file.size / 1024).toStringAsFixed(1)} KB"),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        setState(() => _selectedFiles.removeAt(index));
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // 하단 업로드 확정 버튼
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ElevatedButton(
          onPressed: _selectedFiles.isEmpty ? null : () {
            // 여기에 서버 전송 로직이나 이전 페이지 데이터 전달 로직 추가
            Navigator.pop(context, _selectedFiles);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("업로드 완료", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
        ),
      ),
    );
  }
}