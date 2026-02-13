import 'package:appflowy_editor/appflowy_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:out_ai_dea/colors.dart';
import 'package:out_ai_dea/models/app_models.dart';
import 'package:out_ai_dea/providers/app_data_provider.dart';
import 'package:out_ai_dea/providers/auth_provider.dart';
import 'package:out_ai_dea/screens/pdf_viewer_page.dart';
import 'package:out_ai_dea/widgets/summary_ai_sidebar.dart';
import 'package:out_ai_dea/widgets/summary_side_panel.dart';
import 'package:url_launcher/url_launcher.dart';

class SummaryPage extends ConsumerStatefulWidget {
  final Summary summary;
  final Subject subject;

  const SummaryPage({super.key, required this.summary, required this.subject});

  @override
  ConsumerState<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends ConsumerState<SummaryPage> {
  late EditorState _editorState;
  final TextEditingController _chatController = TextEditingController();

  String? _activePanel;
  bool _isReadOnly = true;
  bool _savingEditor = false;
  bool _loadingHub = false;
  bool _extractingKeywords = false;
  String? _keywordError;
  final Set<String> _keywordRequestedSummaryIds = {};
  final List<Map<String, String>> _messages = [];

  @override
  void initState() {
    super.initState();
    _editorState = EditorState(
      document: markdownToDocument(_markdownFromSummary(widget.summary)),
    );
    _messages.addAll(
      widget.summary.chats.map((c) => {'question': c.question, 'answer': c.answer}),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _hydrateHub());
  }

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  Future<void> _hydrateHub() async {
    setState(() => _loadingHub = true);
    try {
      await ref
          .read(summariesProvider(widget.subject.id).notifier)
          .hydrateSummaryHub(widget.summary.id);
      if (!mounted) return;
      final summary = _currentSummary();
      _editorState = EditorState(
        document: markdownToDocument(_markdownFromSummary(summary)),
      );
      _messages
        ..clear()
        ..addAll(
          summary.chats.map((c) => {'question': c.question, 'answer': c.answer}),
        );
      setState(() {});
    } catch (_) {
      // Keep local rendering if hub fetch fails.
    } finally {
      if (mounted) setState(() => _loadingHub = false);
    }
  }

  Summary _currentSummary() {
    final summaries = ref.read(summariesProvider(widget.subject.id));
    for (final s in summaries) {
      if (s.id == widget.summary.id) return s;
    }
    return widget.summary;
  }

  String _markdownFromSummary(Summary summary) {
    if (summary.content.trim().isNotEmpty) return summary.content;
    if (summary.blocks.isEmpty) return '# 요약 내용이 없습니다.';
    final sorted = [...summary.blocks]
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    return sorted
        .map((b) => b.koreanContent.trim())
        .where((t) => t.isNotEmpty)
        .join('\n\n');
  }

  List<String> _splitMarkdownBlocks(String markdown) {
    return markdown
        .split(RegExp(r'\n\s*\n+'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<void> _saveEditedBlocks(Summary summary) async {
    final latest = await ref.read(apiClientProvider).getSummaryHub(summary.id);
    final blocks = [...latest.blocks]
      ..sort((a, b) => a.sequence.compareTo(b.sequence));
    if (blocks.isEmpty) {
      throw Exception('저장 가능한 블록이 없습니다.');
    }

    final markdown = documentToMarkdown(_editorState.document).trim();
    final editedContents = _splitMarkdownBlocks(markdown);
    if (editedContents.isEmpty) {
      throw Exception('저장할 내용이 없습니다.');
    }

    final api = ref.read(apiClientProvider);
    var changedCount = 0;
    final max = editedContents.length < blocks.length
        ? editedContents.length
        : blocks.length;

    for (var i = 0; i < max; i++) {
      final original = blocks[i].koreanContent.trim();
      final edited = editedContents[i].trim();
      if (edited.isEmpty || edited == original) continue;
      await api.editSummaryBlock(blockId: blocks[i].id, content: edited);
      changedCount++;
    }

    if (editedContents.length > blocks.length && blocks.isNotEmpty) {
      final extras = editedContents.sublist(blocks.length);
      if (extras.isNotEmpty) {
        final last = blocks.last;
        final merged = '${last.koreanContent.trim()}\n\n${extras.join('\n\n')}';
        await api.editSummaryBlock(blockId: last.id, content: merged);
        changedCount++;
      }
    }

    if (changedCount > 0) {
      await _hydrateHub();
    }
  }

  Future<void> _onEditToggle(Summary summary) async {
    if (_savingEditor) return;
    if (_isReadOnly) {
      setState(() => _isReadOnly = false);
      return;
    }

    setState(() => _savingEditor = true);
    try {
      await _saveEditedBlocks(summary);
      if (!mounted) return;
      setState(() => _isReadOnly = true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('편집 내용이 저장되었습니다.')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('편집 저장 실패: $e')));
    } finally {
      if (mounted) setState(() => _savingEditor = false);
    }
  }

  Future<void> _handleSubmitted(String text) async {
    final question = text.trim();
    if (question.isEmpty) return;
    _chatController.clear();
    setState(() => _messages.add({'question': question, 'answer': '답변 생성 중...'}));
    try {
      final chat = await ref
          .read(apiClientProvider)
          .chatWithSummary(summaryId: widget.summary.id, question: question);
      if (!mounted) return;
      setState(() {
        _messages[_messages.length - 1] = {
          'question': question,
          'answer': chat.answer,
        };
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages[_messages.length - 1] = {
          'question': question,
          'answer': '오류: $e',
        };
      });
    }
  }

  Future<void> _extractKeywordsIfNeeded(Summary summary) async {
    if (summary.keywords.isNotEmpty || _extractingKeywords) return;
    if (_keywordRequestedSummaryIds.contains(summary.id)) return;
    _keywordRequestedSummaryIds.add(summary.id);
    setState(() => _extractingKeywords = true);
    try {
      await ref.read(apiClientProvider).extractKeywords(summary.id);
      _keywordError = null;
      if (mounted) await _hydrateHub();
    } catch (e) {
      _keywordError = '키워드 추출 실패: $e';
    } finally {
      if (mounted) setState(() => _extractingKeywords = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref
        .watch(summariesProvider(widget.subject.id))
        .firstWhere((s) => s.id == widget.summary.id, orElse: () => widget.summary);
    final pdfFiles = ref.watch(pdfFilesProvider(widget.subject.id));
    final sourcePdfs = pdfFiles
        .where((f) => summary.sourceFileIds.contains(f.id))
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: HanyangColor.blue,
        elevation: 0,
        title: Text(summary.title, style: const TextStyle(color: Colors.white, fontSize: 18)),
      ),
      body: Column(
        children: [
          _buildActionHeader(summary),
          if (_loadingHub) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  flex: _activePanel != null ? 6 : 10,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: _buildMainEditor(),
                  ),
                ),
                if (_activePanel != null)
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 20, 20),
                      child: _buildSelectedPanel(summary, sourcePdfs),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionHeader(Summary summary) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          _buildEditToggleButton(summary),
          const SizedBox(width: 15),
          const VerticalDivider(width: 1),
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
          _headerBtn('핵심 키워드', Icons.vpn_key, 'KEYWORD'),
          _headerBtn('번역', Icons.translate, 'TRANS'),
          _headerBtn('AI 질의', Icons.bolt, 'AI'),
          const Spacer(),
          _headerBtn('원본 보기', Icons.description, 'SUMMARY'),
        ],
      ),
    );
  }

  Widget _buildEditToggleButton(Summary summary) {
    return InkWell(
      onTap: _savingEditor ? null : () => _onEditToggle(summary),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: _isReadOnly ? Colors.white : Colors.orange,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: _isReadOnly ? HanyangColor.silver : HanyangColor.orange,
          ),
        ),
        child: Row(
          children: [
            Icon(
              _savingEditor
                  ? Icons.sync
                  : (_isReadOnly ? Icons.edit_note : Icons.check_circle_outline),
              size: 20,
              color: _isReadOnly ? Colors.black : Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              _savingEditor ? '저장 중...' : (_isReadOnly ? '편집 시작' : '편집 완료'),
              style: TextStyle(
                color: _isReadOnly ? Colors.black : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerBtn(String text, IconData icon, String id) {
    final isSelected = _activePanel == id;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: () => setState(() => _activePanel = _activePanel == id ? null : id),
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4A56E2) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? const Color(0xFF4A56E2) : const Color(0xFFE0E0E0),
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : Colors.black),
              const SizedBox(width: 8),
              Text(
                text,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainEditor() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: AppFlowyEditor(editorState: _editorState, editable: !_isReadOnly),
    );
  }

  Widget _buildSelectedPanel(Summary summary, List<PdfFile> sourcePdfs) {
    switch (_activePanel) {
      case 'SUMMARY':
        return SummarySidePanel(
          title: '원본 교안',
          icon: Icons.description,
          iconColor: HanyangColor.retroCoral,
          child: sourcePdfs.isEmpty
              ? const Center(child: Text('연결된 원본 파일이 없습니다.'))
              : ListView.builder(
                  itemCount: sourcePdfs.length,
                  itemBuilder: (_, i) {
                    final f = sourcePdfs[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
                        title: Text(f.name, style: const TextStyle(fontSize: 14)),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => PdfViewerPage(pdfFile: f)),
                        ),
                      ),
                    );
                  },
                ),
        );
      case 'KEYWORD':
        _extractKeywordsIfNeeded(summary);
        final keywords = summary.keywords;
        return SummarySidePanel(
          title: '핵심 키워드',
          icon: Icons.vpn_key,
          iconColor: HanyangColor.orange,
          child: _extractingKeywords
              ? const Center(child: CircularProgressIndicator())
              : keywords.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_keywordError ?? '등록된 키워드가 없습니다.'),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () {
                              _keywordRequestedSummaryIds.remove(summary.id);
                              _extractKeywordsIfNeeded(summary);
                            },
                            child: const Text('다시 시도'),
                          ),
                        ],
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: keywords.map((k) {
                        return InkWell(
                          onTap: () => _openExternalKeyword(k),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: HanyangColor.silver,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(k.word, style: const TextStyle(color: Colors.white)),
                          ),
                        );
                      }).toList(),
                    ),
        );
      case 'TRANS':
        final translated = summary.blocks
            .map((b) => b.translatedContent?.trim() ?? '')
            .where((t) => t.isNotEmpty)
            .join('\n\n');
        return SummarySidePanel(
          title: '번역',
          icon: Icons.translate,
          iconColor: Colors.green,
          child: translated.isEmpty
              ? const Center(child: Text('번역된 블록이 없습니다.'))
              : SingleChildScrollView(
                  child: SelectableText(translated, style: const TextStyle(height: 1.5)),
                ),
        );
      case 'AI':
        return SummaryAiSidebar(
          messages: _messages,
          chatController: _chatController,
          onSubmitted: _handleSubmitted,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Future<void> _openExternalKeyword(KeywordItem keyword) async {
    final url = keyword.externalLink?.trim();
    final uri = (url != null && url.isNotEmpty)
        ? Uri.tryParse(url)
        : Uri.parse(
            'https://scholar.google.com/scholar?q=${Uri.encodeComponent(keyword.word)}',
          );
    if (uri == null) return;
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
