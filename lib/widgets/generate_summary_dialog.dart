import 'package:flutter/material.dart';

class GenerateSummaryDialog {
  static void show(
    BuildContext context, {
    required int selectedCount,
    required Future<void> Function() onGenerate,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => _GenerateSummaryDialogContent(
        selectedCount: selectedCount,
        onGenerate: onGenerate,
      ),
    );
  }
}

class _GenerateSummaryDialogContent extends StatefulWidget {
  final int selectedCount;
  final Future<void> Function() onGenerate;

  const _GenerateSummaryDialogContent({
    required this.selectedCount,
    required this.onGenerate,
  });

  @override
  State<_GenerateSummaryDialogContent> createState() => _GenerateSummaryDialogContentState();
}

class _GenerateSummaryDialogContentState extends State<_GenerateSummaryDialogContent> {
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      contentPadding: const EdgeInsets.all(24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!_isGenerating) ...[
            const Icon(Icons.auto_awesome, color: Colors.blue, size: 48),
            const SizedBox(height: 16),
            const Text('AI 정리본 생성', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              '${widget.selectedCount}개의 파일을 분석하여\n새로운 정리본을 생성하시겠습니까?',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () async {
                    setState(() => _isGenerating = true);
                    await widget.onGenerate();
                    if (!context.mounted) return;
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('생성 시작', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: 20),
            const CircularProgressIndicator(strokeWidth: 3),
            const SizedBox(height: 24),
            const Text('AI가 내용을 요약 중입니다...', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            const Text('잠시만 기다려 주세요.', style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
