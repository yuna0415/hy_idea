import 'package:flutter/material.dart';
import 'package:out_ai_dea/colors.dart'; // 사용자 환경에 맞는 색상 파일
import 'summary_page.dart';
import 'package:file_picker/file_picker.dart';
import 'file_page.dart';

class SubjectPage extends StatefulWidget {
  final String subjectName;
  const SubjectPage({required this.subjectName, super.key});

  @override
  State<SubjectPage> createState() => _SubjectPageState();
}

class _SubjectPageState extends State<SubjectPage> {
  final Set<int> _selectedIndices = {};
  final Set<int> _allUsedIndices = {};
  int? _filteringSummaryIndex;

  // 로딩 상태 관리를 위한 변수
  bool _isGenerating = false;

  // 원본 PDF 데이터
  final List<Map<String, String>> _pdfFiles = [
    {"name": "Lean Startup.pdf", "date": "2025-09-02"},
    {"name": "How to use AI.pdf", "date": "2025-09-14"},
    {"name": "How to make MVP.pdf", "date": "2025-09-19"},
  ];

  // 정리본 데이터
  final List<Map<String, dynamic>> _summaryFiles = [
    {
      "title": "The Strategic Lean Startup Framework",
      "date": "2025-09-03",
      "sub": "소스 파일 1개",
      "includedIndices": [0]
    },
    {
      "title": "AI Basic",
      "date": "2025-09-07",
      "sub": "소스 파일 1개",
      "includedIndices": [1]
    },
    {"title": "MVP",
      "date": "2025-09-10",
      "sub": "소스 파일 1개",
      "includedIndices": [2]
    },
  ];

  List<PlatformFile> _tempPickedFiles = [];

  @override
  void initState() {
    super.initState();
    for (var summary in _summaryFiles) {
      _allUsedIndices.addAll(List<int>.from(summary['includedIndices']));
    }
  }

  Future<void> _pickFiles(StateSetter setPopupState) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      setPopupState(() {
        _tempPickedFiles.addAll(result.files);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          backgroundColor: HanyangColor.blue,
          elevation: 0,
          titleSpacing: 24,
          title: Text(widget.subjectName,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
          actions: [
            if (_filteringSummaryIndex != null)
              TextButton.icon(
                onPressed: () => setState(() => _filteringSummaryIndex = null),
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text("전체 보기", style: TextStyle(color: Colors.white)),
              ),
            IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.home, color: Colors.white))
          ]),
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: _buildSummaryList()),
                  const SizedBox(width: 24),
                  Expanded(flex: 5, child: _buildPdfList()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 정리본 리스트 ---
  Widget _buildSummaryList() {
    return Column(
      children: [
        _sectionHeader1("정리본 목록", "AI 정리본 생성", Icons.auto_awesome),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: _summaryFiles.length,
            itemBuilder: (context, index) {
              final data = _summaryFiles[index];
              return _contentCard(
                title: data['title'],
                date: data['date'],
                sub: data['sub'],
                isFiltering: _filteringSummaryIndex == index,
                onCardTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => SummaryPage(title: widget.subjectName,)));
                },
                onIconTap: () {
                  setState(() {
                    _filteringSummaryIndex = (_filteringSummaryIndex == index) ? null : index;
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // --- PDF 리스트 ---
  Widget _buildPdfList() {
    List<int> displayIndices;
    if (_filteringSummaryIndex != null) {
      displayIndices = List<int>.from(_summaryFiles[_filteringSummaryIndex!]['includedIndices']);
    } else {
      displayIndices = List.generate(_pdfFiles.length, (index) => index);
    }

    return Column(
      children: [
        _sectionHeader2(
            _filteringSummaryIndex == null ? "원본 PDF 파일" : "연관된 원본 파일",
            "업로드", const Color(0xFF00C853), Icons.upload),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: displayIndices.length,
            itemBuilder: (context, idx) {
              int actualIndex = displayIndices[idx];
              return _pdfCard(actualIndex, _pdfFiles[actualIndex]['name']!, _pdfFiles[actualIndex]['date']!);
            },
          ),
        ),
      ],
    );
  }

  // --- 섹션 헤더 (정리본) ---
  Widget _sectionHeader1(String title, String btnText, IconData icon) {
    bool canGenerate = _selectedIndices.isNotEmpty && _filteringSummaryIndex == null;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ElevatedButton.icon(
          onPressed: canGenerate ? () => _showGenerateDialog() : null,
          icon: Icon(icon, size: 16, color: Colors.white),
          label: Text(btnText, style: const TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(backgroundColor: canGenerate ? Colors.blue : Colors.grey),
        ),
      ],
    );
  }

  // --- 섹션 헤더 (파일 업로드) ---
  Widget _sectionHeader2(String title, String btnText, Color btnColor, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ElevatedButton.icon(
          onPressed: () {
            _tempPickedFiles.clear();
            showDialog(
              context: context,
              builder: (context) {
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
                              onTap: () => _pickFiles(setPopupState),
                              child: Container(
                                width: double.infinity,
                                height: 160,
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(15),
                                  border: Border.all(color: Colors.blue.withOpacity(0.3), width: 1),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.cloud_upload, size: 48, color: Colors.blue),
                                    SizedBox(height: 12),
                                    Text("파일 찾아보기", style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 16)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text("선택된 파일 (${_tempPickedFiles.length})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(height: 16),
                            Expanded(
                              child: _tempPickedFiles.isEmpty
                                  ? const Center(child: Text("선택된 파일이 없습니다."))
                                  : ListView.builder(
                                itemCount: _tempPickedFiles.length,
                                itemBuilder: (context, index) {
                                  final file = _tempPickedFiles[index];
                                  return ListTile(
                                    leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                                    title: Text(file.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                    subtitle: Text("${(file.size / 1024).toStringAsFixed(1)} KB"),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                                      onPressed: () => setPopupState(() => _tempPickedFiles.removeAt(index)),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(onPressed: () => Navigator.pop(context), child: const Text("취소")),
                                const SizedBox(width: 12),
                                ElevatedButton(
                                  onPressed: _tempPickedFiles.isEmpty ? null : () {
                                    setState(() {
                                      for (var f in _tempPickedFiles) {
                                        _pdfFiles.add({"name": f.name, "date": "2025-03-20"});
                                      }
                                    });
                                    Navigator.pop(context);
                                  },
                                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
                                  child: const Text("업로드 완료", style: TextStyle(color: Colors.white)),
                                ),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
          icon: Icon(icon, size: 16, color: Colors.white),
          label: Text(btnText, style: const TextStyle(color: Colors.white)),
          style: ElevatedButton.styleFrom(backgroundColor: btnColor),
        ),
      ],
    );
  }

  // --- [핵심 수정] 정리본 생성 다이얼로그 (3초 로딩 포함) ---
  void _showGenerateDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // 로딩 중 창이 닫히지 않게 설정
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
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
                  Text('${_selectedIndices.length}개의 파일을 분석하여\n새로운 정리본을 생성하시겠습니까?', textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          // 로딩 상태 시작
                          setDialogState(() => _isGenerating = true);

                          // 인위적인 3초 대기
                          await Future.delayed(const Duration(seconds: 3));

                          if (mounted) {
                            setState(() {
                              List<int> currentSelection = _selectedIndices.toList();
                              _summaryFiles.insert(0, {
                                "title": "Business Model",
                                "date": "2025-09-15",
                                "sub": "소스 파일 ${currentSelection.length}개",
                                "includedIndices": currentSelection,
                              });
                              _allUsedIndices.addAll(_selectedIndices);
                              _selectedIndices.clear();
                              _isGenerating = false;
                            });
                            Navigator.pop(context); // 팝업 닫기
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        child: const Text('생성 시작', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ] else ...[
                  // --- 로딩 중 UI ---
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
        },
      ),
    ).then((_) {
      // 팝업이 닫힐 때 로딩 상태 변수 초기화
      _isGenerating = false;
    });
  }

  Widget _contentCard({required String title, required String date, required String sub, required bool isFiltering, required VoidCallback onCardTap, required VoidCallback onIconTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: isFiltering ? Colors.blue : Colors.grey.shade100, width: isFiltering ? 2 : 1)),
      child: InkWell(
        onTap: onCardTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text("$date  |  $sub", style: const TextStyle(color: Colors.grey, fontSize: 12))])),
              IconButton(icon: Icon(isFiltering ? Icons.arrow_circle_right : Icons.chevron_right, color: isFiltering ? Colors.blue : Colors.grey), onPressed: onIconTap),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pdfCard(int index, String name, String date) {
    bool isSelected = _selectedIndices.contains(index);
    bool isUsed = _allUsedIndices.contains(index);
    return GestureDetector(
      onTap: (){
        Navigator.push(context, MaterialPageRoute(builder: (context) => const FilePage()));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: isUsed ? Colors.grey.shade50 : Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: isSelected ? Colors.blue : Colors.grey.shade100)),
        child: Row(
          children: [
            if (_filteringSummaryIndex == null)
              GestureDetector(
                onTap: isUsed ? null : () { setState(() { isSelected ? _selectedIndices.remove(index) : _selectedIndices.add(index); }); },
                child: Icon(isUsed ? Icons.check_circle : (isSelected ? Icons.check_circle : Icons.radio_button_off), color: isUsed ? Colors.green.shade200 : (isSelected ? Colors.blue : Colors.grey), size: 20),
              ),
            const SizedBox(width: 12),
            const Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 28),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: TextStyle(fontWeight: FontWeight.w600, color: isUsed ? Colors.grey : Colors.black)), Text(date, style: const TextStyle(color: Colors.grey, fontSize: 12))]),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(width: 240, decoration: BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: Colors.grey.shade200))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Padding(padding: EdgeInsets.all(20.0), child: Text("2025-2학기", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), _sidebarItem("HY AI-DEA", Colors.blue, isSelected: true), _sidebarItem("데이터구조론", Colors.green), _sidebarItem("공업경제학", Colors.orange)]));
  }

  Widget _sidebarItem(String title, Color color, {bool isSelected = false}) {
    return ListTile(leading: Icon(Icons.circle, size: 10, color: color), title: Text(title, style: TextStyle(color: isSelected ? Colors.blue : Colors.black87, fontSize: 14)));
  }
}