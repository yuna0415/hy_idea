import 'package:flutter/material.dart';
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

  // 원본 PDF 데이터
  final List<Map<String, String>> _pdfFiles = [
    {"name": "13주차_수송문제.pdf", "date": "2025-03-02"},
    {"name": "14주차_할당문제.pdf", "date": "2025-03-09"},
    {"name": "3주차_딥러닝.pdf", "date": "2025-03-16"},
  ];

  // 정리본 데이터
  final List<Map<String, dynamic>> _summaryFiles = [
    {
      "title": "AI 기초 및 머신러닝 정리",
      "date": "2025-03-10",
      "sub": "소스 파일 1개",
      "includedIndices": [0]
    },
  ];

  // 팝업에서 임시로 선택한 파일들을 담을 리스트
  List<PlatformFile> _tempPickedFiles = [];

  @override
  void initState() {
    super.initState();
    for (var summary in _summaryFiles) {
      _allUsedIndices.addAll(List<int>.from(summary['includedIndices']));
    }
  }

  // 파일 선택 함수 (팝업의 상태를 변경할 수 있도록 setPopupState를 인자로 받음)
  Future<void> _pickFiles(StateSetter setPopupState) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      // 팝업 내부의 리스트를 새로고침
      setPopupState(() {
        _tempPickedFiles.addAll(result.files);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
          elevation: 0,
          titleSpacing: 24,
          title: Text(widget.subjectName,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 22)),
          actions: [
            if (_filteringSummaryIndex != null)
              TextButton.icon(
                onPressed: () => setState(() => _filteringSummaryIndex = null),
                icon: const Icon(Icons.refresh),
                label: const Text("전체 보기"),
              ),
            IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.home, color: Colors.black54))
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

  // --- 섹션 헤더 (파일 업로드 - 대형 팝업 적용) ---
  Widget _sectionHeader2(String title, String btnText, Color btnColor, IconData icon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ElevatedButton.icon(
          onPressed: () {
            _tempPickedFiles.clear(); // 팝업 열 때 임시 리스트 초기화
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

  // --- 기존 위젯들 (사이드바, 카드 등) ---
  void _showGenerateDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('정리본 생성'),
        content: Text('${_selectedIndices.length}개의 파일로 생성합니다.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('취소')),
          TextButton(
            onPressed: () {
              setState(() {
                List<int> currentSelection = _selectedIndices.toList();
                _summaryFiles.insert(0, {
                  "title": "${widget.subjectName} 정리본 #${_summaryFiles.length + 1}",
                  "date": "2025-03-20",
                  "sub": "소스 파일 ${currentSelection.length}개",
                  "includedIndices": currentSelection,
                });
                _allUsedIndices.addAll(_selectedIndices);
                _selectedIndices.clear();
              });
              Navigator.pop(context);
            },
            child: const Text('확인'),
          ),
        ],
      ),
    );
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
        Navigator.push(context, MaterialPageRoute(builder: (context) => FilePage()));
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
    return Container(width: 240, decoration: BoxDecoration(color: Colors.white, border: Border(right: BorderSide(color: Colors.grey.shade200))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Padding(padding: EdgeInsets.all(20.0), child: Text("2025-1학기", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))), _sidebarItem("선형계획법", Colors.blue, isSelected: true), _sidebarItem("데이터구조론", Colors.green), _sidebarItem("공업경제학", Colors.orange)]));
  }

  Widget _sidebarItem(String title, Color color, {bool isSelected = false}) {
    return ListTile(leading: Icon(Icons.circle, size: 10, color: color), title: Text(title, style: TextStyle(color: isSelected ? Colors.blue : Colors.black87, fontSize: 14)));
  }
}