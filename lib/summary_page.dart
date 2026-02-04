import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:flutter/material.dart';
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


  Future<void> _loadPdfFromAssets() async {
    final data = await rootBundle.load('assets/file.pdf');
    setState(() {
      _pdfBytes = data.buffer.asUint8List();
    });
  }
  final List<Map<String, String>> _messages = [];
  late EditorState _editorState;
  final TextEditingController _chatController = TextEditingController();
  String? _activePanel = 'AI';

  static const String _initialMarkdown = r'''
# 📌 공공성 R&D 경제성 평가
&nbsp;
## [1] 공공사업 개요
공공사업은 정부 및 지방자치단체가 주도하며, 국민의 복지 향상을 목적으로 합니다.

### 1. 공공사업의 구분
| 관점 | 공공사업 예시 |
| :--- | :--- |
| **정부** | 고속도로, 국도 |
| **지방자치단체** | 공해방지, 지방도로, 공원 |

---

### 2. 경제성 평가의 주요 차이점
기업 투자와 달리 정부사업은 다음과 같은 특수성이 있습니다.
1. **정량화의 한계**: 국민 복지와 직결되어 수익(편익)을 수치화하기 힘듦
2. **범위의 불확실성**: 편익 수혜 대상과 범위를 결정하기 어려움
3. **사회적 할인율**: 공공사업의 특성상 최저요구보수율 결정이 복잡함

''';

  static const String _translatedMarkdown = r'''
# 📌 AI Analysis Sample Document
&nbsp;
## This is a sample document for AI analysis.
Machine Learning (ML) refers to a field of AI where computers learn from data to find patterns. It can be analyzed more easily through the CAMP platform.

1. Try asking the AI bot on the right.
2. Click the summary button in the top header.
''';

  @override
  void initState() {
    super.initState();
    _editorState = EditorState(
      document: markdownToDocument(_initialMarkdown),
    );
    _loadPdfFromAssets(); // 앱 시작 시 바로 로드
  }

  // 에디터 내용을 변경하는 함수 (이제 번역 적용 시에만 명시적으로 호출됨)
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
        "answer": "시스템이 분석 중입니다... (5초만 기다려주세요)"
      });
    });

    await Future.delayed(const Duration(seconds: 5));

    String aiAnswer = "죄송해요, 그 질문은 아직 학습 중이에요!";
    if (userQuestion.contains("머신러닝")) {
      aiAnswer = "머신러닝은 데이터를 통해 컴퓨터가 스스로 학습하여 패턴을 찾아내는 인공지능의 한 분야입니다.";
    } else if (userQuestion.contains("CAMP")) {
      aiAnswer = "CAMP는 효율적인 데이터 분석을 돕는 통합 플랫폼 기술입니다!";
    }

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
        backgroundColor: Colors.blue,
        elevation: 0,
        title: Text(
          widget.title,
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: () {
              _editorState.undoManager.undo();
            },
          ),

// Redo 버튼
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: () {
              _editorState.undoManager.redo();
            },
          ),
          SizedBox(width: 10,),
          _buildHeaderButton("키워드 보기", Icons.vpn_key, 'KEYWORD'),
          _buildHeaderButton("번역하기", Icons.translate, 'TRANS'),
          _buildHeaderButton("AI 봇", Icons.bolt, 'AI'),
          const Spacer(),
          _buildHeaderButton("원본 보기", Icons.description, 'SUMMARY'),

        ],
      ),
    );
  }

  Widget _buildHeaderButton(String text, IconData icon, String panelId) {
    bool isSelected = _activePanel == panelId;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: () {
          _toggleSidePanel(panelId);
          // [수정] 여기서 에디터 내용을 바꾸는 로직(_updateEditorContent)을 삭제했습니다.
        },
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
              Text(text, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 13, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedPanel() {
    switch (_activePanel) {
      case 'SUMMARY':
        return _buildSidePanel(title: "원본 데이터 정보", icon: Icons.description, iconColor: Colors.purple,
            child: Container(
                color: Colors.white,
                margin: EdgeInsets.all(0),
                padding: EdgeInsets.all(0),
                child: _pdfBytes == null
                    ? const Center(child: CircularProgressIndicator()) // 로딩 중 표시
                    : PdfPreview(
                  build: (format) => _pdfBytes!,
                    pdfPreviewPageDecoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.white,
                    ),

                  useActions: false,
                  canDebug: false,
                  canChangeOrientation: false,
)
            ),);
      case 'KEYWORD':
        return _buildSidePanel(title: "핵심 키워드", icon: Icons.vpn_key, iconColor: Colors.orange, child: const Text("#Flutter #AI #CAMP"));
      case 'TRANS':
        return _buildSidePanel(
            title: "실시간 번역",
            icon: Icons.translate,
            iconColor: Colors.green,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Expanded(
                    child: SingleChildScrollView(
                        child: Text(
                            _translatedMarkdown,
                            style: TextStyle(color: Colors.black54, height: 1.5)
                        )
                    )
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () => _updateEditorContent(_translatedMarkdown),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                  ),
                  child: const Text("번역본 적용하기", style: TextStyle(fontWeight: FontWeight.bold)),
                )
              ],
            )
        );
      case 'AI': return _buildAiSidebar();
      default: return const SizedBox.shrink();
    }
  }

  Widget _buildMainEditor() {
    return Container(
      padding: const EdgeInsets.only(top: 80),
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
                final isWait = _messages[index]['answer']!.contains("분석 중");
                return Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(child: Text("Q: ${_messages[index]['question']}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                        const SizedBox(height: 5),
                        Text("A: ${_messages[index]['answer']}", style: TextStyle(color: isWait ? Colors.grey : Colors.black87)),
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