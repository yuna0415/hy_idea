import 'dart:convert';
import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:flutter/material.dart';
import 'package:out_ai_dea/colors.dart';
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: SummaryPage(title: "AI 문서 어시스턴트"),
  ));
}

class SummaryPage extends StatefulWidget {
  final String title;
  const SummaryPage({required this.title, super.key});

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  Uint8List? _pdfBytes;
  late EditorState _editorState;
  final TextEditingController _chatController = TextEditingController();

  // --- 상태 관리 변수 ---
  String? _activePanel = 'AI';
  bool _isReadOnly = true;
  final List<Map<String, String>> _messages = [];

  // --- 가짜 데이터 (JSON/Map 구조로 변경) ---
  static const Map<String, dynamic> _initialData = {
    "title": "Section 01: The Lean Canvas Framework",
    "content": "The Lean Canvas is an agile, one-page business plan framework designed for high-uncertainty environments. It deconstructs a business concept into nine actionable building blocks to prioritize problems, solutions, and unique value propositions over traditional planning."
  };

  static const Map<String, dynamic> _translatedData = {
    "title": "Section 01: The Lean Canvas Framework",
    "sections": [
      {
        "heading": "1. Problem & Solution Alignment",
        "items": [
          {
            "en": "Structural Change: In the Lean Canvas, 'Key Partners' and 'Key Activities' are replaced with 'Problem' and 'Solution'.",
            "ko": "구조적 변화: 린 캔버스에서는 '핵심 파트너'와 '핵심 활동'이 '문제'와 '해결책'으로 대체됩니다."
          },
          {
            "en": "The Top 3 Problems: Startups must list the most critical 'hair on fire' problems.",
            "ko": "상위 3가지 문제: 스타트업은 타겟 고객이 직면한 가장 시급한 문제들을 나열해야 합니다."
          }
        ]
      },
      {
        "heading": "2. Unique Value & Unfair Advantage",
        "items": [
          {
            "en": "Unique Value Proposition (UVP): This is a single, compelling message explaining why the product is different.",
            "ko": "고유 가치 제안 (UVP): 제품이 왜 다른지 설명하는 하나의 설득력 있는 메시지입니다."
          }
        ]
      }
    ],
    "keywords": ["#Lean Canvas", "#Startup", "#Market Reach"]
  };

  @override
  void initState() {
    super.initState();
    // JSON 데이터를 마크다운 형식으로 변환하여 에디터 초기화
    _editorState = EditorState(
      document: markdownToDocument("# ${_initialData['title']}\n\n${_initialData['content']}"),
    );
    _loadPdfFromAssets();
  }

  // JSON 데이터를 마크다운 문자열로 직렬화하는 헬퍼 함수
  String _convertToMarkdown(Map<String, dynamic> data) {
    StringBuffer sb = StringBuffer();
    sb.writeln("# ${data['title']}");
    if (data.containsKey('sections')) {
      for (var section in data['sections']) {
        sb.writeln("\n## ${section['heading']}");
        for (var item in section['items']) {
          sb.writeln("\n* ${item['en']}");
          sb.writeln("  ${item['ko']}");
        }
      }
    }
    return sb.toString();
  }

  Future<void> _loadPdfFromAssets() async {
    try {
      final data = await rootBundle.load('assets/Lean.pdf');
      setState(() {
        _pdfBytes = data.buffer.asUint8List();
      });
    } catch (e) {
      debugPrint("PDF 로드 실패: $e");
    }
  }

  void _updateEditorContent(String markdown) {
    setState(() {
      _editorState = EditorState(
        document: markdownToDocument(markdown),
      );
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("내용이 에디터에 적용되었습니다."), duration: Duration(seconds: 1)),
    );
  }

  void _toggleSidePanel(String panelName) {
    setState(() {
      _activePanel = (_activePanel == panelName) ? null : panelName;
    });
  }

  void _handleSubmitted(String text) async {
    if (text.trim().isEmpty) return;
    final userQuestion = text;
    _chatController.clear();

    setState(() {
      _messages.add({
        "question": userQuestion,
        "answer": "시스템이 분석 중입니다..."
      });
    });

    await Future.delayed(const Duration(seconds: 1));

    String aiAnswer = "압도적 우위(Unfair Advantage)는 경쟁자가 쉽게 모방할 수 없는 독점적 자산을 의미합니다.";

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
        backgroundColor: HanyangColor.blue,
        elevation: 0,
        title: const Text(
          'The Strategic Lean Startup Framework',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          _buildActionHeader(),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: 7,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: _buildMainEditor(),
                  ),
                ),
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

  Widget _buildActionHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: Row(
        children: [
          _buildEditToggleButton(),
          const SizedBox(width: 15),
          const VerticalDivider(width: 1, thickness: 1, indent: 5, endIndent: 5),
          const SizedBox(width: 15),
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: _isReadOnly ? null : () => _editorState.undoManager.undo(),
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: _isReadOnly ? null : () => _editorState.undoManager.redo(),
          ),
          const SizedBox(width: 10),
          _buildHeaderButton("키워드 보기", Icons.vpn_key, 'KEYWORD'),
          _buildHeaderButton("번역하기", Icons.translate, 'TRANS'),
          _buildHeaderButton("AI 봇", Icons.bolt, 'AI'),
          const Spacer(),
          _buildHeaderButton("원본 보기", Icons.description, 'SUMMARY'),
        ],
      ),
    );
  }

  Widget _buildEditToggleButton() {
    return InkWell(
      onTap: () => setState(() => _isReadOnly = !_isReadOnly),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _isReadOnly ? Colors.white : Colors.orange,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _isReadOnly ? HanyangColor.silver : HanyangColor.orange),
        ),
        child: Row(
          children: [
            Icon(
              _isReadOnly ? Icons.edit_note : Icons.check_circle_outline,
              size: 20,
              color: _isReadOnly ? Colors.black : Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              _isReadOnly ? "편집 시작" : "편집 완료",
              style: TextStyle(
                color: _isReadOnly ? Colors.black: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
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
              Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.black),
              const SizedBox(width: 8),
              Text(text, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainEditor() {
    return Container(
      padding: const EdgeInsets.only(top: 40, bottom: 20, left: 20, right: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: AppFlowyEditor(
        editorState: _editorState,
        editable: !_isReadOnly,
      ),
    );
  }

  Widget _buildSelectedPanel() {
    switch (_activePanel) {
      case 'SUMMARY':
        return _buildSidePanel(title: "원본 데이터 정보", icon: Icons.description, iconColor: HanyangColor.retroCoral,
            child: _pdfBytes == null
                ? const Center(child: CircularProgressIndicator())
                : PdfPreview(build: (format) => _pdfBytes!, useActions: false, canDebug: false)
        );
      case 'KEYWORD':
        final keywords = _translatedData['keywords'] as List<String>;
        return _buildSidePanel(title: "핵심 키워드", icon: Icons.vpn_key, iconColor: HanyangColor.orange,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: keywords.map((k) => Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: HanyangColor.silver, borderRadius: BorderRadius.circular(8)),
                child: Text(k, style: const TextStyle(color: Colors.white)),
              )).toList(),
            ));
      case 'TRANS':
        final transMarkdown = _convertToMarkdown(_translatedData);
        return _buildSidePanel(
            title: "실시간 번역",
            icon: Icons.translate,
            iconColor: Colors.green,
            child: Column(
              children: [
                Expanded(child: SingleChildScrollView(child: Text(transMarkdown, style: const TextStyle(color: Colors.black54, height: 1.5)))),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _updateEditorContent(transMarkdown),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 50)),
                  child: const Text("번역본 적용하기"),
                )
              ],
            )
        );
      case 'AI': return _buildAiSidebar();
      default: return const SizedBox.shrink();
    }
  }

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
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Q: ${_messages[index]['question']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
                        const SizedBox(height: 5),
                        Text("A: ${_messages[index]['answer']}", style: const TextStyle(color: Colors.black87)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          TextField(
            controller: _chatController,
            onSubmitted: (text) => _handleSubmitted(text),
            decoration: InputDecoration(
              hintText: "질문을 입력하세요...",
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              suffixIcon: IconButton(icon: const Icon(Icons.send), onPressed: () => _handleSubmitted(_chatController.text)),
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