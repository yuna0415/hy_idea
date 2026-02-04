import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:flutter/material.dart';

final editorState = EditorState.blank(withInitialText: true); // with an empty paragraph
final editor = AppFlowyEditor(
  editorState: editorState,
);

class SummaryPage extends StatefulWidget {
  final String title;
  const SummaryPage({
    required this.title,super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // 배경색
      appBar: AppBar(
        backgroundColor: const Color(0xFF4A56E2), // 상단 파란색 바
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        actions: [
          _buildTopButton("번역", isSelected: false),
          _buildTopButton("AI 봇", isSelected: true),
          const SizedBox(width: 20),
        ],
      ),
      body: Row(
        children: [
          // 좌측 메인 콘텐츠
          Expanded(
            flex: 8,
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.0),
              child: _buildMainContent(),
            ),
          ),
          // 우측 AI 어시스턴트 사이드바
          Expanded(
            flex: 3,
            child: _buildSidebar(),
          ),
        ],
      ),
    );
  }

  Widget _buildTopButton(String text, {bool isSelected = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(color: isSelected ? Colors.black : Colors.white),
      ),
    );
  }

  Widget _buildMainContent() {
    return Container(
      width: double.infinity,
      height: 1000,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child:
      Container(
        height: 800,
        width: double.infinity,
        color: Colors.white,
        alignment: Alignment.topLeft,
        child: AppFlowyEditor(
          editorState: EditorState.blank(),
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 20, 20, 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: Column(
        children: [
          const ListTile(
            leading: CircleAvatar(backgroundColor: Colors.blue, child: Icon(Icons.bolt, color: Colors.white)),
            title: Text("AI 어시스턴트", style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text("언제든지 질문하세요"),
          ),
          const Spacer(),
          TextField(
            decoration: InputDecoration(
              hintText: "무엇이든 물어보세요...",
              suffixIcon: const Icon(Icons.send, color: Colors.blue),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildQuickButton(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      child: OutlinedButton(
        onPressed: () {},
        style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
        child: Text(text),
      ),
    );
  }
}