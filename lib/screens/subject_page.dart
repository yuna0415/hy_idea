import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:out_ai_dea/colors.dart';
import 'package:out_ai_dea/models/app_models.dart';
import 'package:out_ai_dea/providers/app_data_provider.dart';
import 'package:out_ai_dea/screens/pdf_viewer_page.dart';
import 'package:out_ai_dea/screens/summary_page.dart';

final filteringSummaryIdProvider = StateProvider.family<String?, String>(
  (ref, subjectId) => null,
);

class SubjectPage extends ConsumerStatefulWidget {
  final Subject subject;

  const SubjectPage({super.key, required this.subject});

  @override
  ConsumerState<SubjectPage> createState() => _SubjectPageState();
}

class _SubjectPageState extends ConsumerState<SubjectPage> {
  final Set<String> _selectedPdfIds = {};
  final List<PlatformFile> _tempPickedFiles = [];

  bool _uploading = false;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        ref.read(pdfFilesProvider(widget.subject.id).notifier).fetchIfNeeded(),
        ref.read(summariesProvider(widget.subject.id).notifier).fetchIfNeeded(),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final pdfFiles = ref.watch(pdfFilesProvider(widget.subject.id));
    final summaries = ref.watch(summariesProvider(widget.subject.id));
    final usedIds = ref.watch(usedPdfIdsProvider(widget.subject.id));
    final filteringId = ref.watch(filteringSummaryIdProvider(widget.subject.id));
    final subjectsInSemester = ref.watch(
      subjectsProvider(widget.subject.semesterId),
    );

    final displayPdfs = filteringId != null
        ? pdfFiles
              .where(
                (f) => summaries
                    .where((s) => s.id == filteringId)
                    .expand((s) => s.sourceFileIds)
                    .contains(f.id),
              )
              .toList()
        : pdfFiles;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: HanyangColor.blue,
        title: Text(
          widget.subject.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (filteringId != null)
            TextButton.icon(
              onPressed: () =>
                  ref
                      .read(filteringSummaryIdProvider(widget.subject.id).notifier)
                      .state = null,
              icon: const Icon(Icons.refresh, color: Colors.white, size: 18),
              label: const Text('필터 해제', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: Row(
        children: [
          SizedBox(
            width: 280,
            child: Material(
              color: Colors.white,
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        '정리본 목록',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView.builder(
                        itemCount: subjectsInSemester.length,
                        itemBuilder: (context, i) {
                          final s = subjectsInSemester[i];
                          final isCurrent = s.id == widget.subject.id;
                          return ListTile(
                            leading: Icon(
                              Icons.folder,
                              color: Color(int.parse(s.colorHex)),
                              size: 24,
                            ),
                            title: Text(
                              s.name,
                              style: TextStyle(
                                fontWeight: isCurrent
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isCurrent ? HanyangColor.blue : null,
                              ),
                            ),
                            onTap: () {
                              if (!isCurrent) {
                                ref
                                        .read(
                                          filteringSummaryIdProvider(
                                            widget.subject.id,
                                          ).notifier,
                                        )
                                        .state =
                                    null;
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => SubjectPage(subject: s),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _buildSummaryList(summaries, filteringId),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: _buildPdfList(
                      displayPdfs,
                      usedIds,
                      filteringId != null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryList(List<Summary> summaries, String? filteringId) {
    final canGenerate =
        _selectedPdfIds.isNotEmpty && filteringId == null && !_generating;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '과목 요약',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: canGenerate ? _generateSummary : null,
              icon: _generating
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.auto_awesome,
                      size: 16,
                      color: Colors.white,
                    ),
              label: const Text(
                'AI 요약 생성',
                style: TextStyle(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: canGenerate ? HanyangColor.blue : Colors.grey,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: summaries.isEmpty
              ? const Center(child: Text('요약이 없습니다.'))
              : ListView.builder(
                  itemCount: summaries.length,
                  itemBuilder: (context, i) {
                    final s = summaries[i];
                    final isFiltering = filteringId == s.id;
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isFiltering
                              ? HanyangColor.blue
                              : Colors.grey.shade200,
                          width: isFiltering ? 2 : 1,
                        ),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        title: Text(
                          s.title,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${s.date}  |  ${s.sourceFileIds.length}개의 파일',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        trailing: IconButton(
                          icon: Icon(
                            isFiltering
                                ? Icons.arrow_circle_right
                                : Icons.chevron_right,
                            color: isFiltering
                                ? HanyangColor.blue
                                : Colors.grey,
                          ),
                          onPressed: () =>
                              ref
                                  .read(
                                    filteringSummaryIdProvider(
                                      widget.subject.id,
                                    ).notifier,
                                  )
                                  .state = isFiltering
                              ? null
                              : s.id,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SummaryPage(
                              summary: s,
                              subject: widget.subject,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPdfList(
    List<PdfFile> pdfFiles,
    Set<String> usedIds,
    bool isFiltering,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isFiltering ? '필터 해제' : 'PDF 파일 목록',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            ElevatedButton.icon(
              onPressed: (isFiltering || _uploading) ? null : _showUploadDialog,
              icon: _uploading
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.upload, size: 16, color: Colors.white),
              label: const Text('업로드', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00C853),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: pdfFiles.isEmpty
              ? const Center(child: Text('업로드된 PDF 파일이 없습니다.'))
              : ListView.builder(
                  itemCount: pdfFiles.length,
                  itemBuilder: (context, i) {
                    final f = pdfFiles[i];
                    final isUsed = usedIds.contains(f.id);
                    final isSelected = _selectedPdfIds.contains(f.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: isFiltering
                            ? null
                            : GestureDetector(
                                onTap: isUsed
                                    ? null
                                    : () => setState(
                                        () => isSelected
                                            ? _selectedPdfIds.remove(f.id)
                                            : _selectedPdfIds.add(f.id),
                                      ),
                                child: Icon(
                                  isUsed
                                      ? Icons.check_circle
                                      : (isSelected
                                            ? Icons.check_circle
                                            : Icons.radio_button_off),
                                  color: isUsed
                                      ? Colors.green.shade200
                                      : (isSelected
                                            ? HanyangColor.blue
                                            : Colors.grey),
                                  size: 24,
                                ),
                              ),
                        title: Text(
                          f.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: isUsed ? Colors.grey : Colors.black,
                          ),
                        ),
                        subtitle: Text(
                          f.date,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.picture_as_pdf,
                          color: Colors.redAccent,
                          size: 28,
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PdfViewerPage(pdfFile: f),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Future<void> _generateSummary() async {
    setState(() => _generating = true);
    try {
      await ref
          .read(summariesProvider(widget.subject.id).notifier)
          .generateSummary(_selectedPdfIds.toList());
      setState(() => _selectedPdfIds.clear());
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('요약 생성 완료')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('요약 생성 실패: $e')));
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  void _showUploadDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setPopup) {
            return AlertDialog(
              title: const Text('파일 업로드'),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () async {
                        final result = await FilePicker.platform.pickFiles(
                          allowMultiple: true,
                          type: FileType.custom,
                          allowedExtensions: ['pdf'],
                          withData: true,
                        );
                        if (result != null) {
                          setPopup(() => _tempPickedFiles.addAll(result.files));
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: 120,
                        decoration: BoxDecoration(
                          color: HanyangColor.blue.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: HanyangColor.blue.withValues(alpha: 0.3),
                          ),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cloud_upload,
                              size: 40,
                              color: HanyangColor.blue,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'PDF 파일 업로드',
                              style: TextStyle(
                                color: HanyangColor.blue,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '선택된 파일 (${_tempPickedFiles.length})',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Flexible(
                      child: _tempPickedFiles.isEmpty
                          ? const Center(child: Text('선택된 파일이 없습니다.'))
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: _tempPickedFiles.length,
                              itemBuilder: (_, i) => ListTile(
                                dense: true,
                                leading: const Icon(
                                  Icons.picture_as_pdf,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                                title: Text(
                                  _tempPickedFiles[i].name,
                                  style: const TextStyle(fontSize: 13),
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () => setPopup(
                                    () => _tempPickedFiles.removeAt(i),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _tempPickedFiles.clear();
                    Navigator.pop(ctx);
                  },
                  child: const Text('취소'),
                ),
                FilledButton(
                  onPressed: _tempPickedFiles.isEmpty
                      ? null
                      : () async {
                          setState(() => _uploading = true);
                          try {
                            await ref
                                .read(
                                  pdfFilesProvider(widget.subject.id).notifier,
                                )
                                .uploadFiles(_tempPickedFiles);
                            _tempPickedFiles.clear();
                            if (ctx.mounted) Navigator.pop(ctx);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('파일 업로드 완료')),
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('파일 업로드 실패: $e')),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _uploading = false);
                          }
                        },
                  child: const Text('파일 업로드'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
