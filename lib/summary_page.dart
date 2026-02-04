import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:flutter/material.dart';



class SummaryPage extends StatefulWidget {
  final String title;
  const SummaryPage({required this.title, super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  final List<Map<String, String>> _messages = [];
  late EditorState _editorState;
  final TextEditingController _chatController = TextEditingController();
  String? _activePanel = 'AI';


  @override
  void initState() {
    super.initState();

    // 1. 마크다운 형식으로 초기 데이터 정의
    const markdown = r'''
# 📌 AI 분석 샘플 문서 

## 이 문서는 에디터의 초기 데이터 샘플입니다.
머신러닝(ML)이란 컴퓨터가 학습하는 기술을 의미하며, CAMP 플랫폼을 통해 더 쉽게 분석할 수 있습니다.

1. 우측 AI 봇에게 질문해 보세요.
2. 상단 헤더의 버튼을 눌러 요약본을 확인하세요.
''';

    // 2. 가이드라인에 나온 공식 방식으로 EditorState 생성
    _editorState = EditorState(
      document: markdownToDocument(markdown),
    );
  }

  void _toggleSidePanel(String panelName) {
    setState(() {
      _activePanel = (_activePanel == panelName) ? null : panelName;
    });
  }

  // ★ 시스템적으로 5초를 기다리는 핵심 로직
  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;

    final userQuestion = text;
    _chatController.clear();

    // 1. 즉시 질문을 리스트에 추가하고 "분석 중" 상태로 표시
    setState(() {
      _messages.add({
        "question": userQuestion,
        "answer": "시스템이 분석 중입니다... (5초만 기다려주세요)"
      });

    });

    // 2. ★ 5초간 시스템 대기 (딜레이)
    await Future.delayed(const Duration(seconds: 5));

    // 3. 답변 로직 결정
    String aiAnswer = "죄송해요, 그 질문은 아직 학습 중이에요!";
    if (userQuestion.contains("머신러닝")) {
      aiAnswer = "머신러닝은 데이터를 통해 컴퓨터가 스스로 학습하여 패턴을 찾아내는 인공지능의 한 분야입니다.";
    } else if (userQuestion.contains("CAMP")) {
      aiAnswer = "CAMP는 어쩌고 저쩌고 하는 아주 멋진 기술입니다!";
    }

    // 4. 5초 후 결과 업데이트
    if (mounted) {
      setState(() {
        _messages.last["answer"] = aiAnswer;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(color: Color(0xFF2D3436), fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          _buildActionHeader(), // 상단 버튼 헤더
          Expanded(
            child: Row(
              children: [
                // 메인 에디터 영역
                Expanded(
                  flex: 7,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: _buildMainEditor(),
                  ),
                ),
                // 사이드 패널 영역
                if (_activePanel != null)
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 20, 20),
                      child: _buildSelectedPanel(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- 헤더 버튼 영역 ---
  Widget _buildActionHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: Row(
        children: [
          _buildHeaderButton("원본 보기", Icons.description, 'SUMMARY'),
          _buildHeaderButton("키워드 보기", Icons.vpn_key, 'KEYWORD'),
          _buildHeaderButton("번역하기", Icons.translate, 'TRANS'),
          _buildHeaderButton("AI 봇", Icons.bolt, 'AI'),
        ],
      ),
    );
  }

  Widget _buildHeaderButton(String text, IconData icon, String panelId) {
    bool isSelected = _activePanel == panelId;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: () => _toggleSidePanel(panelId),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4A56E2) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSelected ? const Color(0xFF4A56E2) : const Color(0xFFE0E0E0)),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.black54),
              const SizedBox(width: 8),
              Text(text, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedPanel() {
    switch (_activePanel) {
      case 'SUMMARY': return _buildSidePanel(title: "문서 요약", icon: Icons.description, iconColor: Colors.purple, child: const Text("요약 결과..."));
      case 'KEYWORD': return _buildSidePanel(title: "핵심 키워드", icon: Icons.vpn_key, iconColor: Colors.orange, child: const Text("#Tag #AI"));
      case 'TRANS': return _buildSidePanel(title: "실시간 번역", icon: Icons.translate, iconColor: Colors.green, child: const Center(child: Text("번역 결과")));
      case 'AI': return _buildAiSidebar();
      default: return const SizedBox.shrink();
    }
  }

  // --- 에디터 스타일 수정 버전 ---
  Widget _buildMainEditor() {
    return Container(
      padding:EdgeInsets.only(top: 100),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: AppFlowyEditor(
        editorState: _editorState,
      ),
    );
  }

  // --- AI 봇 사이드바 (5초 대기 시각화) ---
  Widget _buildAiSidebar() {
    return _buildSidePanel(
      title: "AI 어시스턴트",
      icon: Icons.bolt,
      iconColor: Colors.blue,
      child: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final isLast = index == _messages.length - 1;
                final isWait = _messages[index]['answer']!.contains("분석 중");
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Q: ${_messages[index]['question']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                      const SizedBox(height: 5),
                      Text(
                        "A: ${_messages[index]['answer']}",
                        style: TextStyle(color: (isWait && isLast) ? Colors.grey : Colors.black87),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          TextField(
            controller: _chatController,
            onSubmitted: (text) => _handleSubmitted(text), // 로직 연결
            decoration: InputDecoration(
              hintText: "질문을 입력하세요...",
              suffixIcon: IconButton(
                icon: const Icon(Icons.send, color: Colors.blue),
                onPressed: () => _handleSubmitted(_chatController.text),
              ),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidePanel({required String title, required IconData icon, required Color iconColor, required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundColor: iconColor, radius: 14, child: Icon(icon, color: Colors.white, size: 14)),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(height: 30),
          Expanded(child: child),
        ],
      ),
    );
  }
}