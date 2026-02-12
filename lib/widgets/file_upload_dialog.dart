import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class FileUploadDialog extends StatelessWidget {
  final List<PlatformFile> tempPickedFiles;
  final Future<void> Function(void Function(void Function())) pickFiles;
  final void Function(int index, [VoidCallback? afterRemove]) removeFile;
  final VoidCallback onCancel;
  final VoidCallback onUploadComplete;

  const FileUploadDialog({
    super.key,
    required this.tempPickedFiles,
    required this.pickFiles,
    required this.removeFile,
    required this.onCancel,
    required this.onUploadComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 40, vertical: 80),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: StatefulBuilder(
        builder: (context, setPopupState) {
          return Container(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("파일 업로드", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text("업로드할 파일을 선택하세요 (PDF, 이미지 등)", style: TextStyle(color: Colors.grey)),
                const SizedBox(height: 24),
                InkWell(
                  onTap: () => pickFiles(setPopupState),
                  child: Container(
                    width: double.infinity,
                    height: 160,
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.blue.withValues(alpha: 0.3), width: 1),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cloud_upload, size: 48, color: Colors.blue),
                        SizedBox(height: 12),
                        Text("파일 찾아보기", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text("선택된 파일 (${tempPickedFiles.length})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                Expanded(
                  child: tempPickedFiles.isEmpty
                      ? const Center(child: Text("선택된 파일이 없습니다."))
                      : ListView.builder(
                          itemCount: tempPickedFiles.length,
                          itemBuilder: (context, index) {
                            final file = tempPickedFiles[index];
                            return ListTile(
                              leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                              title: Text(file.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                              subtitle: Text("${(file.size / 1024).toStringAsFixed(1)} KB"),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () {
                                  removeFile(index, () => setPopupState(() {}));
                                },
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(onPressed: onCancel, child: const Text("취소")),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: tempPickedFiles.isEmpty ? null : onUploadComplete,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text("업로드 완료", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
