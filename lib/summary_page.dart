import 'package:flutter/material.dart';

class SummaryPage extends StatefulWidget {
  final String title;
  const SummaryPage({super.key, required this.title});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  bool showTranslation = false;
  bool showSource = false;
  bool showAI = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          // 도구 모음
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.blue[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _toolButton('번역 생성', Icons.translate, () => setState(() => showTranslation = !showTranslation)),
                _toolButton('원본 보기', Icons.description, () => setState(() => showSource = !showSource)),
                _toolButton('주요 키워드', Icons.key, () {}),
                _toolButton('AI 도우미', Icons.smart_toy, () => setState(() => showAI = !showAI)),
              ],
            ),
          ),
          // 메인 뷰
          Expanded(
            child: Row(
              children: [
                // 정리본 (두 페이지 보기 시뮬레이션)
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(40),
                    color: Colors.grey[200],
                    child: Row(
                      children: [
                        Expanded(child: Card(child: Container(padding: const EdgeInsets.all(20), child: const Text('정리본 페이지 1...')))),
                        const SizedBox(width: 20),
                        Expanded(child: Card(child: Container(padding: const EdgeInsets.all(20), child: const Text('정리본 페이지 2...')))),
                      ],
                    ),
                  ),
                ),
                // 가변 사이드 패널
                if (showTranslation || showSource || showAI)
                  Expanded(
                    flex: 1,
                    child: Container(
                      decoration: BoxDecoration(border: Border(left: BorderSide(color: Colors.grey[300]!))),
                      child: _buildSidePanel(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolButton(String label, IconData icon, VoidCallback onTap) {
    return TextButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label));
  }

  Widget _buildSidePanel() {
    if (showAI) {
      return const Column(
        children: [
          Padding(padding: EdgeInsets.all(16), child: Text('AI 챗봇', style: TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Center(child: Text('무엇이든 물어보세요!'))),
          TextField(decoration: InputDecoration(hintText: '질문 입력...', contentPadding: EdgeInsets.all(16))),
        ],
      );
    }
    if (showTranslation) {
      return Column(
        children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('번역된 내용', style: TextStyle(fontWeight: FontWeight.bold))),
          const Expanded(child: Padding(padding: EdgeInsets.all(16), child: Text('Translated text goes here...'))),
          ElevatedButton(onPressed: () {}, child: const Text('정리본에 넣기')),
          const SizedBox(height: 16),
        ],
      );
    }
    return const Center(child: Text('패널 내용'));
  }
}