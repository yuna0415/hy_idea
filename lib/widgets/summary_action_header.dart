import 'package:flutter/material.dart';
import 'package:out_ai_dea/colors.dart';

class SummaryActionHeader extends StatelessWidget {
  final bool isReadOnly;
  final VoidCallback onEditToggle;
  final EditorCallbacks editorCallbacks;
  final String activePanel;
  final void Function(String panelId) onPanelToggle;

  const SummaryActionHeader({
    super.key,
    required this.isReadOnly,
    required this.onEditToggle,
    required this.editorCallbacks,
    required this.activePanel,
    required this.onPanelToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE), width: 1)),
      ),
      child: Row(
        children: [
          _buildEditToggleButton(context),
          const SizedBox(width: 15),
          const VerticalDivider(width: 1, thickness: 1, indent: 5, endIndent: 5),
          const SizedBox(width: 15),
          IconButton(
            icon: const Icon(Icons.undo),
            onPressed: isReadOnly ? null : editorCallbacks.onUndo,
          ),
          IconButton(
            icon: const Icon(Icons.redo),
            onPressed: isReadOnly ? null : editorCallbacks.onRedo,
          ),
          const SizedBox(width: 10),
          _buildHeaderButton(context, "키워드 보기", Icons.vpn_key, 'KEYWORD'),
          _buildHeaderButton(context, "번역하기", Icons.translate, 'TRANS'),
          _buildHeaderButton(context, "AI 봇", Icons.bolt, 'AI'),
          const Spacer(),
          _buildHeaderButton(context, "원본 보기", Icons.description, 'SUMMARY'),
        ],
      ),
    );
  }

  Widget _buildEditToggleButton(BuildContext context) {
    return InkWell(
      onTap: onEditToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isReadOnly ? Colors.white : Colors.orange,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isReadOnly ? HanyangColor.silver : HanyangColor.orange),
        ),
        child: Row(
          children: [
            Icon(
              isReadOnly ? Icons.edit_note : Icons.check_circle_outline,
              size: 20,
              color: isReadOnly ? Colors.black : Colors.white,
            ),
            const SizedBox(width: 8),
            Text(
              isReadOnly ? "편집 시작" : "편집 완료",
              style: TextStyle(
                color: isReadOnly ? Colors.black : Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderButton(BuildContext context, String text, IconData icon, String panelId) {
    final isSelected = activePanel == panelId;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: () => onPanelToggle(panelId),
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
              Text(
                text,
                style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EditorCallbacks {
  final VoidCallback? onUndo;
  final VoidCallback? onRedo;

  EditorCallbacks({this.onUndo, this.onRedo});
}
